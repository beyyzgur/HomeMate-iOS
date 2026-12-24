import mqtt from "mqtt";

const BASE = "home/washer-01";

// Programların süresi (dakika) ve izin verdiği en yüksek değerler
const PROGRAMS = {
  cotton: { minutes: 155, temperature: 40, maxTemperature: 90, maxSpin: 1400 },
  eco: { minutes: 210, temperature: 40, maxTemperature: 60, maxSpin: 1400 },
  synthetic: { minutes: 120, temperature: 40, maxTemperature: 60, maxSpin: 1200 },
  bedding: { minutes: 140, temperature: 60, maxTemperature: 90, maxSpin: 1200 },
  dark: { minutes: 100, temperature: 30, maxTemperature: 40, maxSpin: 1200 },
  wool: { minutes: 45, temperature: 30, maxTemperature: 40, maxSpin: 800 },
  quick: { minutes: 28, temperature: 30, maxTemperature: 40, maxSpin: 1400 },
  spin: { minutes: 15, temperature: 0, maxTemperature: 0, maxSpin: 1400 },
};
const TEMPERATURES = [0, 20, 30, 40, 60, 90];
const SPIN_SPEEDS = [0, 600, 800, 1000, 1200, 1400];
const EXTRA_MINUTES = { prewash: 18, extraRinse: 12, easyIron: 0 };
const ROOM_TEMPERATURE = 20;

const IDLE = {
  status: "idle", program: null, phase: null,
  temperature: ROOM_TEMPERATURE, drumSpeed: 0, remainingMinutes: 0, totalMinutes: 0,
};

let state = { ...IDLE };
let settings = null;
let lastCommandId = null;

const client = mqtt.connect("mqtt://localhost:1883", {
  // Makine aniden koparsa broker bunu onun adına yayınlar
  will: { topic: `${BASE}/online`, payload: "false", qos: 1, retain: true },
});

function publishState() {
  client.publish(`${BASE}/state`, JSON.stringify(state), { qos: 1, retain: true });
}

// Uygulamaya güvenmeyiz: makine ayarları kendisi de kontrol eder
function isValid(s) {
  if (!s || !Object.hasOwn(PROGRAMS, s.program) || !Array.isArray(s.extras)) return false;
  const limits = PROGRAMS[s.program];
  return TEMPERATURES.includes(s.temperature) && s.temperature <= limits.maxTemperature
    && SPIN_SPEEDS.includes(s.spinSpeed) && s.spinSpeed <= limits.maxSpin
    && s.extras.every((extra) => Object.hasOwn(EXTRA_MINUTES, extra));
}

function totalMinutes(s) {
  const program = PROGRAMS[s.program];
  if (s.program === "spin") return program.minutes;
  const heating = s.temperature > program.temperature && s.temperature >= 60 ? 15 : 0;
  return [...new Set(s.extras)].reduce((sum, extra) => sum + EXTRA_MINUTES[extra], program.minutes + heating);
}

// Aşamayı, su sıcaklığını ve tambur devrini geçen süreye göre hesaplar
function updateReadings() {
  const progress = 1 - state.remainingMinutes / state.totalMinutes;
  if (settings.program === "spin" || progress >= 0.82) state.phase = "spinning";
  else state.phase = progress < 0.6 ? "washing" : "rinsing";

  const heated = Math.min(1, progress / 0.2) * Math.max(0, settings.temperature - ROOM_TEMPERATURE);
  state.temperature = state.phase === "washing" ? Math.round(ROOM_TEMPERATURE + heated) : ROOM_TEMPERATURE;
  const speeds = { washing: 50, rinsing: 90, spinning: settings.spinSpeed };
  state.drumSpeed = state.status === "running" ? speeds[state.phase] : 0;
}

function handle({ id, action, settings: requested }) {
  if (!id || id === lastCommandId) return; // QoS 1 aynı komutu iki kez getirebilir
  lastCommandId = id;

  const { status } = state;
  if (action === "start" && (status === "idle" || status === "finished") && isValid(requested)) {
    settings = requested;
    const minutes = totalMinutes(settings);
    state = { ...IDLE, status: "running", program: settings.program, remainingMinutes: minutes, totalMinutes: minutes };
    updateReadings();
  } else if (action === "pause" && status === "running") {
    state.status = "paused";
    updateReadings();
  } else if (action === "resume" && status === "paused") {
    state.status = "running";
    updateReadings();
  } else if (action === "stop" && (status === "running" || status === "paused")) {
    state = { ...IDLE };
  } else {
    console.log("Geçersiz komut:", action, "durum:", status);
    return;
  }
  console.log("Komut:", action, "->", state.status, state.program ?? "");
  publishState();
}

client.on("connect", () => {
  console.log("Broker'a bağlandı");
  client.subscribe(`${BASE}/command`, { qos: 1 });
  client.publish(`${BASE}/online`, "true", { qos: 1, retain: true });
  publishState();
});

client.on("message", (topic, payload) => {
  try {
    handle(JSON.parse(payload.toString()));
  } catch {
    console.log("Bozuk mesaj yok sayıldı");
  }
});

client.on("error", (error) => console.log("Hata:", error.message));

// Hızlandırılmış zaman: her saniye toplam sürenin yaklaşık 1/45'i geçer
setInterval(() => {
  if (state.status !== "running") return;
  state.remainingMinutes = Math.max(0, state.remainingMinutes - Math.ceil(state.totalMinutes / 45));
  if (state.remainingMinutes === 0) state = { ...state, status: "finished", drumSpeed: 0, temperature: ROOM_TEMPERATURE };
  else updateReadings();
  publishState();
}, 1000);
