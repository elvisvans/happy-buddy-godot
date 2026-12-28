/* Happy Buddy (Godot Web) — Hardened iPad Safari Audio, TTS, Safe-Area & Storage Bridge */
(function () {
  "use strict";

  var ua = String(navigator.userAgent || "");
  var isIOS = /iPhone|iPad|iPod/i.test(ua) || (navigator.platform === "MacIntel" && Number(navigator.maxTouchPoints || 0) > 1);
  var isSafari = /^((?!chrome|android|crios|fxios|edgios).)*safari/i.test(ua) || isIOS;

  // Tiny 44-byte valid silent PCM WAV for blessing <audio> inside an iOS Safari user gesture
  var SILENT_WAV = "data:audio/wav;base64,UklGRigAAABXQVZFZm10IBIAAAABAAEARKwAAIhYAQACABAAAABkYXRhAgAAAAEA";

  var audioEl = null;
  var voiceEl = null;
  var voiceUnlocked = false;
  var voiceManifest = null;
  var voiceManifestPromise = null;
  var voiceBaseUrl = "assets/voices/en/";
  var voicePackVersion = "2";
  var voiceRandomIdx = 0;
  var currentSrc = "";
  var currentLoop = true;
  var currentVol = 0.42;
  var userWantsMusic = false;
  var pendingPlay = null;
  var audioUnlocked = false;
  var ttsWarmed = false;
  var cachedVoices = [];
  var speakSeq = 0;
  var speakTimer = null;
  var keepAliveTimer = null;
  var activeUtterances = [];

  function ensureAudio() {
    if (!audioEl) {
      audioEl = document.createElement("audio");
      audioEl.setAttribute("playsinline", "");
      audioEl.setAttribute("webkit-playsinline", "");
      audioEl.preload = "auto";
      audioEl.loop = true;
      audioEl.volume = currentVol;
      audioEl.style.display = "none";
      if (document.body) {
        document.body.appendChild(audioEl);
      } else {
        window.addEventListener("DOMContentLoaded", function () {
          if (audioEl && !audioEl.parentNode) document.body.appendChild(audioEl);
        });
      }
    }
    return audioEl;
  }

  function ensureVoiceAudio() {
    if (!voiceEl) {
      voiceEl = document.createElement("audio");
      voiceEl.setAttribute("playsinline", "");
      voiceEl.setAttribute("webkit-playsinline", "");
      voiceEl.preload = "auto";
      voiceEl.loop = false;
      voiceEl.volume = 1.0;
      voiceEl.style.display = "none";
      if (document.body) {
        document.body.appendChild(voiceEl);
      } else {
        window.addEventListener("DOMContentLoaded", function () {
          if (voiceEl && !voiceEl.parentNode) document.body.appendChild(voiceEl);
        });
      }
    }
    return voiceEl;
  }

  function preloadVoiceManifest() {
    if (voiceManifest) return Promise.resolve(voiceManifest);
    if (voiceManifestPromise) return voiceManifestPromise;
    if (typeof window.fetch !== "function") return Promise.resolve(null);
    voiceManifestPromise = window.fetch(voiceBaseUrl + "manifest.json?v=" + voicePackVersion, { cache: "no-cache" })
      .then(function (resp) { return resp && resp.ok ? resp.json() : null; })
      .then(function (data) {
        if (data && typeof data === "object" && data.shared) {
          voiceManifest = data;
          if (data.version) voicePackVersion = String(data.version);
        }
        return voiceManifest;
      })
      .catch(function () { return null; });
    return voiceManifestPromise;
  }

  preloadVoiceManifest();

  function refreshVoices() {
    try {
      if (window.speechSynthesis && typeof window.speechSynthesis.getVoices === "function") {
        var list = window.speechSynthesis.getVoices();
        if (list && list.length) {
          cachedVoices = Array.prototype.slice.call(list);
        }
      }
    } catch (_) {}
    return cachedVoices;
  }

  if (window.speechSynthesis) {
    refreshVoices();
    try {
      if (typeof window.speechSynthesis.addEventListener === "function") {
        window.speechSynthesis.addEventListener("voiceschanged", refreshVoices);
      } else {
        window.speechSynthesis.onvoiceschanged = refreshVoices;
      }
    } catch (_) {}
  }

  function attemptPlayElement(el) {
    try {
      var p = el.play();
      if (p && typeof p.then === "function") {
        p.then(function () {
          audioUnlocked = true;
          pendingPlay = null;
        }).catch(function () {
          // Blocked until next real user gesture on iOS Safari — keep pendingPlay queued
          if (userWantsMusic && currentSrc) {
            pendingPlay = { src: currentSrc, loop: currentLoop, vol: currentVol };
          }
        });
      } else {
        audioUnlocked = true;
        pendingPlay = null;
      }
    } catch (_) {}
  }

  function warmUpSpeech() {
    if (ttsWarmed || !window.speechSynthesis) return;
    try {
      refreshVoices();
      if (isIOS || isSafari) {
        // Silent 1-space warmup inside user gesture unlocks iOS Safari SpeechSynthesis
        if (!window.speechSynthesis.speaking && !window.speechSynthesis.pending) {
          var wu = new SpeechSynthesisUtterance(" ");
          wu.volume = 0;
          wu.rate = 10;
          wu.lang = "en-US";
          window.speechSynthesis.speak(wu);
        }
      }
      ttsWarmed = true;
    } catch (_) {}
  }

  function unlockFromGesture() {
    try {
      var el = ensureAudio();
      // If music was requested before gesture unlock, immediately start it now!
      if (pendingPlay && userWantsMusic) {
        var req = pendingPlay;
        pendingPlay = null;
        currentSrc = req.src;
        currentLoop = req.loop !== false;
        currentVol = typeof req.vol === "number" ? Math.max(0, Math.min(1, req.vol)) : 0.42;
        el.loop = currentLoop;
        el.volume = currentVol;
        var enc = encodeURI(currentSrc);
        if (!el.src || el.src.indexOf(enc) === -1) {
          el.src = enc;
        }
        attemptPlayElement(el);
      } else if (userWantsMusic && currentSrc && el.paused) {
        attemptPlayElement(el);
      } else if (!audioUnlocked) {
        // Silently bless the <audio> element during the user's first tap so later async play() succeeds on iPad Safari
        var prevSrc = el.getAttribute("src") || "";
        var prevLoop = el.loop;
        var prevVol = el.volume;
        el.loop = false;
        el.volume = 0;
        el.src = SILENT_WAV;
        var sp = el.play();
        if (sp && typeof sp.then === "function") {
          sp.then(function () {
            audioUnlocked = true;
            try { el.pause(); } catch (_) {}
            el.loop = prevLoop;
            el.volume = prevVol;
            if (prevSrc) {
              el.src = prevSrc;
            } else {
              el.removeAttribute("src");
              el.load();
            }
          }).catch(function () {
            el.loop = prevLoop;
            el.volume = prevVol;
          });
        } else {
          audioUnlocked = true;
          try { el.pause(); } catch (_) {}
          el.loop = prevLoop;
          el.volume = prevVol;
        }
      }
    } catch (_) {}

    try {
      var vel = ensureVoiceAudio();
      if (!voiceUnlocked && vel.paused && !vel.getAttribute("src")) {
        vel.loop = false;
        vel.volume = 0;
        vel.src = SILENT_WAV;
        var vp = vel.play();
        if (vp && typeof vp.then === "function") {
          vp.then(function () {
            voiceUnlocked = true;
            // Only pause/clear if real speech hasn't already taken over voiceEl!
            if (vel.src === SILENT_WAV) {
              try { vel.pause(); } catch (_) {}
              vel.volume = 1.0;
              vel.removeAttribute("src");
              vel.load();
            }
          }).catch(function () {
            if (vel.src === SILENT_WAV) vel.volume = 1.0;
          });
        } else {
          voiceUnlocked = true;
          if (vel.src === SILENT_WAV) {
            try { vel.pause(); } catch (_) {}
            vel.volume = 1.0;
          }
        }
      }
    } catch (_) {}

    warmUpSpeech();
  }

  // Capture-phase listeners without { once: true } so iPad Safari always recovers if first event wasn't activation-eligible
  ["touchstart", "touchend", "pointerdown", "click", "keydown"].forEach(function (ev) {
    window.addEventListener(ev, function () {
      if (!audioUnlocked || !voiceUnlocked || !ttsWarmed || pendingPlay || (userWantsMusic && audioEl && audioEl.paused)) {
        unlockFromGesture();
      }
    }, { passive: true, capture: true });
  });

  // Recover cleanly when returning from background / Lock Screen on iPad Safari
  function handleResumeVisibility() {
    try {
      if (document.visibilityState === "visible") {
        refreshVoices();
        if (window.speechSynthesis && window.speechSynthesis.paused) {
          window.speechSynthesis.resume();
        }
        if (userWantsMusic && currentSrc && audioEl && audioEl.paused) {
          attemptPlayElement(audioEl);
        }
      }
    } catch (_) {}
  }
  document.addEventListener("visibilitychange", handleResumeVisibility);
  window.addEventListener("pageshow", handleResumeVisibility);

  window.hbAudio = {
    unlock: function () {
      unlockFromGesture();
      return audioUnlocked;
    },
    isUnlocked: function () {
      return audioUnlocked;
    },
    play: function (src, loop, vol) {
      try {
        var el = ensureAudio();
        userWantsMusic = true;
        currentLoop = loop !== false;
        currentVol = typeof vol === "number" ? Math.max(0, Math.min(1, vol)) : 0.42;
        el.loop = currentLoop;
        el.volume = currentVol;
        var enc = encodeURI(src);
        if (currentSrc !== src || !el.src || el.src.indexOf(enc) === -1) {
          currentSrc = src;
          el.src = enc;
        }
        pendingPlay = { src: currentSrc, loop: currentLoop, vol: currentVol };
        attemptPlayElement(el);
        return true;
      } catch (_) {
        return false;
      }
    },
    stop: function () {
      userWantsMusic = false;
      pendingPlay = null;
      try {
        if (audioEl) {
          audioEl.pause();
          audioEl.currentTime = 0;
        }
      } catch (_) {}
    },
    pause: function () {
      userWantsMusic = false;
      pendingPlay = null;
      try {
        if (audioEl) audioEl.pause();
      } catch (_) {}
    },
    setVolume: function (vol) {
      currentVol = Math.max(0, Math.min(1, Number(vol) || 0.42));
      try {
        if (audioEl) audioEl.volume = currentVol;
      } catch (_) {}
    },
    isPlaying: function () {
      return Boolean(audioEl && !audioEl.paused && !audioEl.ended && audioEl.currentTime >= 0);
    },
    currentTrack: function () {
      return currentSrc;
    }
  };

  var BUDDY_ORDER = ["bunny", "cat", "dog", "dino", "shark", "bear", "pig"];

  var BUDDY_PROFILES = {
    bunny: {
      id: "bunny",
      personality: "Sweet & lively",
      enPitch: 1.38, enRate: 0.90,
      zhPitch: 1.24, zhRate: 0.93,
      enPrefs: ["samantha", "jenny", "zira"],
      zhPrefs: ["mei-jia", "meijia", "hanhan", "tracy"]
    },
    cat: {
      id: "cat",
      personality: "Gentle & melodic",
      enPitch: 1.26, enRate: 0.85,
      zhPitch: 1.16, zhRate: 0.88,
      enPrefs: ["victoria", "aria", "zira"],
      zhPrefs: ["ting-ting", "tingting", "yating", "tracy"]
    },
    dog: {
      id: "dog",
      personality: "Cheerful & bouncy",
      enPitch: 1.14, enRate: 0.96,
      zhPitch: 1.08, zhRate: 0.98,
      enPrefs: ["karen", "sara", "zira"],
      zhPrefs: ["huihui", "mei-jia", "meijia", "tracy"]
    },
    dino: {
      id: "dino",
      personality: "Curious & bubbly",
      enPitch: 1.32, enRate: 0.88,
      zhPitch: 1.20, zhRate: 0.91,
      enPrefs: ["moira", "libby", "zira"],
      zhPrefs: ["yaoyao", "xiaoxiao", "tracy"]
    },
    shark: {
      id: "shark",
      personality: "Bright & playful",
      enPitch: 1.44, enRate: 0.94,
      zhPitch: 1.28, zhRate: 0.96,
      enPrefs: ["tessa", "sonia", "zira"],
      zhPrefs: ["xiaoyi", "hiumaan", "tracy"]
    },
    bear: {
      id: "bear",
      personality: "Warm & cozy",
      enPitch: 1.00, enRate: 0.82,
      zhPitch: 0.96, zhRate: 0.84,
      enPrefs: ["hazel", "ava", "zira"],
      zhPrefs: ["yating", "sin-ji", "sinji", "tracy"]
    },
    pig: {
      id: "pig",
      personality: "Silly & giggly",
      enPitch: 1.20, enRate: 1.00,
      zhPitch: 1.12, zhRate: 1.02,
      enPrefs: ["susan", "clara", "zira"],
      zhPrefs: ["hiugaai", "hanhan", "tracy"]
    }
  };

  var LEGACY_PRESETS = {
    kid: {
      id: "bunny",
      enPitch: 1.45, enRate: 0.86,
      zhPitch: 1.25, zhRate: 0.90,
      enPrefs: BUDDY_PROFILES.bunny.enPrefs,
      zhPrefs: BUDDY_PROFILES.bunny.zhPrefs
    },
    soft: {
      id: "cat",
      enPitch: 1.10, enRate: 0.82,
      zhPitch: 1.10, zhRate: 0.90,
      enPrefs: BUDDY_PROFILES.cat.enPrefs,
      zhPrefs: BUDDY_PROFILES.cat.zhPrefs
    },
    normal: {
      id: "bear",
      enPitch: 1.00, enRate: 0.95,
      zhPitch: 1.00, zhRate: 0.90,
      enPrefs: BUDDY_PROFILES.bear.enPrefs,
      zhPrefs: BUDDY_PROFILES.bear.zhPrefs
    }
  };

  var MALE_WORD_RE = /\bmale\b/;
  var MALE_NAME_RE = /\b(?:david|mark|daniel|george|guy|alex|fred|tom|oliver|ryan|christopher|eric|steffan|andrew|brian|roger|tony|jason|davis|jacob|liam|arthur|aaron|albert|bruce|ralph|lee|rishi|danny|kangkang|zhiwei|wanlung|yunxi|yunjian|yunyang)(?:multilingual)?(?:neural)?\b/;

  var EN_FEMALE_HINTS = [
    "zira", "aria", "jenny", "samantha", "karen", "moira", "tessa",
    "victoria", "sara", "hazel", "susan", "libby", "sonia", "clara",
    "natasha", "eva", "allison", "ava", "nicky", "kathy",
    "shelley", "sandy", "flo", "emma", "michelle", "ana", "maisie",
    "lily", "alice", "heart", "bella", "sky", "nova", "sarah", "female"
  ];
  var ZH_MANDARIN_FEMALE_HINTS = [
    "hanhan", "yating", "huihui", "yaoyao", "xiaoxiao", "xiaoyi",
    "mei-jia", "meijia", "ting-ting", "tingting", "ya-fang", "yafang", "female"
  ];
  var ZH_CANTONESE_FEMALE_HINTS = [
    "tracy", "hiugaai", "hiumaan", "sin-ji", "sinji", "female"
  ];

  function isMaleNameString(str) {
    if (!str) return false;
    var norm = String(str).toLowerCase().replace(/_/g, " ");
    return MALE_WORD_RE.test(norm) || MALE_NAME_RE.test(norm);
  }

  function isMaleVoice(voiceOrName) {
    if (!voiceOrName) return false;
    if (typeof voiceOrName === "string") {
      return isMaleNameString(voiceOrName);
    }
    return (
      isMaleNameString(voiceOrName.name) ||
      isMaleNameString(voiceOrName.voiceURI) ||
      isMaleNameString(voiceOrName.id)
    );
  }

  function getBuddyProfile(buddyId) {
    var key = String(buddyId || "").toLowerCase();
    return BUDDY_PROFILES[key] || BUDDY_PROFILES.bunny;
  }

  function normalizeLang(v) {
    return String((v && (v.lang || v.language)) || "").toLowerCase().replace(/_/g, "-");
  }

  function voiceMatchesHint(v, hint) {
    var h = String(hint || "").toLowerCase();
    var hCompact = h.replace(/-/g, "");
    var parts = [
      String((v && v.name) || "").toLowerCase(),
      String((v && (v.voiceURI || v.id)) || "").toLowerCase()
    ];
    for (var i = 0; i < parts.length; i++) {
      var p = parts[i];
      if (!p) continue;
      if (p.indexOf(h) >= 0 || p.replace(/-/g, "").indexOf(hCompact) >= 0) {
        return true;
      }
    }
    return false;
  }

  function pickFemaleVoice(isZh, dialect, buddyId, voicesOverride) {
    var voices = Array.isArray(voicesOverride)
      ? voicesOverride
      : (cachedVoices.length ? cachedVoices : refreshVoices());
    if (!voices || !voices.length) return null;

    var profile = getBuddyProfile(buddyId);
    var buddyIdx = Math.max(0, BUDDY_ORDER.indexOf(profile.id));

    var langPool = voices.filter(function (v) {
      if (!v) return false;
      var lang = normalizeLang(v);
      if (isZh) {
        return lang.indexOf("zh") === 0 || lang.indexOf("yue") === 0 || lang.indexOf("cmn") === 0;
      }
      return lang.indexOf("en") === 0;
    });
    if (!langPool.length) return null;

    var nonMale = langPool.filter(function (v) {
      return !isMaleVoice(v);
    });
    if (!nonMale.length) return null;

    var buckets = [];
    if (isZh) {
      var wantYue = dialect === "cantonese";
      var primary = [];
      var secondary = [];
      for (var i = 0; i < nonMale.length; i++) {
        var v = nonMale[i];
        var lang = normalizeLang(v);
        var isPrimary = wantYue
          ? (lang.indexOf("zh-hk") === 0 || lang.indexOf("yue") === 0)
          : (lang.indexOf("zh-tw") === 0 || lang.indexOf("zh-cn") === 0 || lang.indexOf("cmn") === 0 || lang === "zh" || lang.indexOf("zh-han") === 0);
        if (isPrimary) primary.push(v);
        else secondary.push(v);
      }
      if (primary.length) buckets.push(primary);
      if (secondary.length) buckets.push(secondary);
    } else {
      buckets.push(nonMale);
    }

    var prefs = isZh ? profile.zhPrefs : profile.enPrefs;
    var generalHints = isZh
      ? (dialect === "cantonese"
          ? ZH_CANTONESE_FEMALE_HINTS.concat(ZH_MANDARIN_FEMALE_HINTS)
          : ZH_MANDARIN_FEMALE_HINTS.concat(ZH_CANTONESE_FEMALE_HINTS))
      : EN_FEMALE_HINTS;

    for (var b = 0; b < buckets.length; b++) {
      var bucket = buckets[b];
      for (var p = 0; p < prefs.length; p++) {
        var prefMatches = bucket.filter(function (v) {
          return voiceMatchesHint(v, prefs[p]);
        });
        if (prefMatches.length) {
          return prefMatches[buddyIdx % prefMatches.length];
        }
      }
      var femaleMatches = bucket.filter(function (v) {
        for (var g = 0; g < generalHints.length; g++) {
          if (voiceMatchesHint(v, generalHints[g])) return true;
        }
        return false;
      });
      if (femaleMatches.length) {
        return femaleMatches[buddyIdx % femaleMatches.length];
      }
      if (bucket.length) {
        return bucket[buddyIdx % bucket.length];
      }
    }

    return null;
  }

  function stopKeepAlive() {
    if (keepAliveTimer) {
      clearInterval(keepAliveTimer);
      keepAliveTimer = null;
    }
  }

  function startKeepAlive() {
    if (!isSafari) return;
    stopKeepAlive();
    keepAliveTimer = setInterval(function () {
      try {
        if (!window.speechSynthesis || (!window.speechSynthesis.speaking && !window.speechSynthesis.pending)) {
          stopKeepAlive();
          return;
        }
        if (window.speechSynthesis.paused) {
          window.speechSynthesis.resume();
        }
      } catch (_) {
        stopKeepAlive();
      }
    }, 3500);
  }

  function normVoiceKey(str) {
    return String(str || "").trim().toLowerCase().replace(/\s+/g, " ");
  }

  function lookupVoiceRel(text, effectiveBuddy, actualBuddy) {
    if (!voiceManifest) return "";
    var key = normVoiceKey(text);
    if (!key) return "";
    var byBuddy = voiceManifest.by_buddy || {};
    var shared = voiceManifest.shared || {};

    var tryKey = function (k) {
      if (effectiveBuddy && byBuddy[effectiveBuddy] && byBuddy[effectiveBuddy][k]) {
        return byBuddy[effectiveBuddy][k];
      }
      if (actualBuddy && actualBuddy !== effectiveBuddy && byBuddy[actualBuddy] && byBuddy[actualBuddy][k]) {
        return byBuddy[actualBuddy][k];
      }
      if (shared[k]) return shared[k];
      // Fallback: check other buddies (e.g. Friend Cameo "Hi! I'm Cat!" while playing as Bunny)
      for (var bi = 0; bi < BUDDY_ORDER.length; bi++) {
        var ob = BUDDY_ORDER[bi];
        if (byBuddy[ob] && byBuddy[ob][k]) return byBuddy[ob][k];
      }
      return "";
    };

    var rel = tryKey(key);
    if (rel) return rel;
    var stripped = key.replace(/[!?.]+$/, "").trim();
    if (stripped && stripped !== key) {
      rel = tryKey(stripped);
      if (rel) return rel;
    }
    return "";
  }

  function resolveVoiceUrls(text, buddyId, enVoiceMode) {
    if (!voiceManifest) return [];
    var mode = String(enVoiceMode || "buddy").toLowerCase();
    var actualBuddy = BUDDY_PROFILES[String(buddyId || "").toLowerCase()] ? String(buddyId).toLowerCase() : "bunny";
    var effectiveBuddy = actualBuddy;
    if (BUDDY_PROFILES[mode]) {
      effectiveBuddy = mode;
    } else if (mode === "random") {
      effectiveBuddy = BUDDY_ORDER[voiceRandomIdx % BUDDY_ORDER.length];
      voiceRandomIdx++;
    }

    var single = lookupVoiceRel(text, effectiveBuddy, actualBuddy);
    if (single) return [voiceBaseUrl + single + "?v=" + voicePackVersion];

    // Support composite 2-sentence feedback lines (e.g. "That's the Apple. Find the Banana!")
    var parts = String(text || "").trim().split(/(?<=[.!?])\s+/).filter(Boolean);
    if (parts.length > 1) {
      var urls = [];
      for (var i = 0; i < parts.length; i++) {
        var r = lookupVoiceRel(parts[i], effectiveBuddy, actualBuddy);
        if (!r) return [];
        urls.push(voiceBaseUrl + r + "?v=" + voicePackVersion);
      }
      return urls;
    }
    return [];
  }

  function cancelSpeechInternal() {
    speakSeq++;
    if (speakTimer) {
      clearTimeout(speakTimer);
      speakTimer = null;
    }
    stopKeepAlive();
    activeUtterances = [];
    try {
      if (voiceEl) {
        voiceEl.onended = null;
        voiceEl.onerror = null;
        if (!voiceEl.paused) {
          voiceEl.pause();
        }
        voiceEl.currentTime = 0;
      }
    } catch (_) {}
    var didCancel = false;
    try {
      if (window.speechSynthesis && (window.speechSynthesis.speaking || window.speechSynthesis.pending || window.speechSynthesis.paused)) {
        window.speechSynthesis.cancel();
        didCancel = true;
      }
    } catch (_) {}
    return didCancel;
  }

  function playVoiceUrlQueue(urls, mySeq, onDone, onFail) {
    var idx = 0;
    var playNext = function () {
      if (mySeq !== speakSeq) return;
      if (idx >= urls.length) {
        if (onDone) onDone();
        return;
      }
      var el = ensureVoiceAudio();
      var url = encodeURI(urls[idx++]);
      var settled = false;
      var finishOk = function () {
        if (settled) return;
        settled = true;
        el.onended = null;
        el.onerror = null;
        playNext();
      };
      var finishErr = function () {
        if (settled) return;
        settled = true;
        el.onended = null;
        el.onerror = null;
        if (mySeq === speakSeq && onFail) onFail();
      };
      el.onended = finishOk;
      el.onerror = finishErr;
      el.loop = false;
      el.volume = 1.0;
      try {
        el.src = url;
        var p = el.play();
        if (p && typeof p.then === "function") {
          p.then(function () {
            voiceUnlocked = true;
          }).catch(finishErr);
        } else {
          voiceUnlocked = true;
        }
      } catch (_) {
        finishErr();
      }
    };
    playNext();
  }

  window.hbSpeech = {
    BUDDY_PROFILES: BUDDY_PROFILES,
    isMaleVoice: isMaleVoice,
    getBuddyProfile: getBuddyProfile,
    pickFemaleVoice: pickFemaleVoice,
    hasVoicePack: function () {
      return Boolean(voiceManifest && voiceManifest.voices);
    },
    previewVoice: function (voiceKey, fallbackBuddyId) {
      try {
        cancelSpeechInternal();
        var mySeq = speakSeq;
        var k = String(voiceKey || "").toLowerCase();
        var chosen = BUDDY_PROFILES[k]
          ? k
          : (k === "random"
              ? BUDDY_ORDER[(voiceRandomIdx++) % BUDDY_ORDER.length]
              : (BUDDY_PROFILES[String(fallbackBuddyId || "").toLowerCase()] ? String(fallbackBuddyId).toLowerCase() : "bunny"));
        var url = voiceBaseUrl + chosen + "/preview.mp3?v=" + voicePackVersion;
        playVoiceUrlQueue([url], mySeq, null, function () {
          // Graceful fallback to female SpeechSynthesis if preview MP3 fails
          if (mySeq !== speakSeq) return;
          window.hbSpeech.speak(JSON.stringify([{ text: "Hi! Let's play and learn together!", zh: false }]), "mandarin", chosen, chosen);
        });
      } catch (_) {}
    },
    isReady: function () {
      return Boolean(window.speechSynthesis || voiceManifest);
    },
    warmUp: function () {
      warmUpSpeech();
      preloadVoiceManifest();
      return ttsWarmed;
    },
    cancel: function () {
      cancelSpeechInternal();
    },
    speak: function (segmentsJson, dialect, voicePresetOrBuddyId, enVoiceMode) {
      try {
        var segments = JSON.parse(segmentsJson || "[]");
        if (!Array.isArray(segments) || !segments.length) return;

        var hadActive = cancelSpeechInternal();
        var mySeq = speakSeq;
        preloadVoiceManifest();

        var key = String(voicePresetOrBuddyId || "").toLowerCase();
        var profile = BUDDY_PROFILES[key] || LEGACY_PRESETS[key] || BUDDY_PROFILES.bunny;
        var buddyId = profile.id || "bunny";
        var vMode = String(enVoiceMode || "buddy").toLowerCase();

        var enqueueAll = function () {
          if (mySeq !== speakSeq) return;
          refreshVoices();
          try {
            if (window.speechSynthesis && window.speechSynthesis.paused) {
              window.speechSynthesis.resume();
            }
          } catch (_) {}

          var cleanSegs = segments.filter(function (s) { return s && String(s.text || "").trim().length > 0; });
          if (!cleanSegs.length) return;

          var speakUtterance = function (seg, onDone) {
            if (mySeq !== speakSeq || !window.speechSynthesis) {
              if (onDone) onDone();
              return;
            }
            var u = new SpeechSynthesisUtterance(String(seg.text));
            var isZh = Boolean(seg.zh);
            u.lang = isZh ? (dialect === "cantonese" ? "zh-HK" : "zh-TW") : "en-US";
            u.pitch = isZh ? profile.zhPitch : profile.enPitch;
            u.rate = isZh ? profile.zhRate : profile.enRate;
            var v = pickFemaleVoice(isZh, dialect, buddyId);
            if (v) u.voice = v;

            // Retain utterance reference until done (prevents iOS Safari mid-utterance GC bug!)
            activeUtterances.push(u);
            var finished = false;
            var advance = function () {
              if (finished) return;
              finished = true;
              var pos = activeUtterances.indexOf(u);
              if (pos >= 0) activeUtterances.splice(pos, 1);
              if (mySeq !== speakSeq) return;
              if (onDone) onDone();
            };
            u.onend = advance;
            u.onerror = advance;
            startKeepAlive();
            window.speechSynthesis.speak(u);
          };

          var speakAt = function (idx) {
            if (mySeq !== speakSeq || idx >= cleanSegs.length) {
              if (mySeq === speakSeq) stopKeepAlive();
              return;
            }
            var seg = cleanSegs[idx];
            var nextStep = function () {
              if (mySeq !== speakSeq) return;
              if (idx + 1 < cleanSegs.length) speakAt(idx + 1);
              else stopKeepAlive();
            };

            if (!seg.zh) {
              var clipUrls = resolveVoiceUrls(String(seg.text), buddyId, vMode);
              if (clipUrls.length) {
                playVoiceUrlQueue(clipUrls, mySeq, nextStep, function () {
                  speakUtterance(seg, nextStep);
                });
                return;
              }
            }
            speakUtterance(seg, nextStep);
          };

          speakAt(0);
        };

        // On iOS/Safari, wait 40ms after cancel() before speaking to prevent WebKit silent-drop freeze
        if (hadActive && isSafari) {
          speakTimer = setTimeout(function () {
            speakTimer = null;
            enqueueAll();
          }, 40);
        } else {
          enqueueAll();
        }
      } catch (_) {}
    }
  };

  window.hbStorage = {
    get: function (key) {
      try { return window.localStorage.getItem(String(key)) || ""; } catch (_) { return ""; }
    },
    set: function (key, val) {
      try { window.localStorage.setItem(String(key), String(val)); return true; } catch (_) { return false; }
    }
  };

  function readCssPxVar(name) {
    try {
      var raw = window.getComputedStyle(document.documentElement).getPropertyValue(name);
      var num = parseFloat(raw);
      return isFinite(num) && num > 0 ? Math.round(num) : 0;
    } catch (_) {
      return 0;
    }
  }

  window.hbViewport = {
    info: function () {
      try {
        var vw = (window.visualViewport && window.visualViewport.width) || window.innerWidth || document.documentElement.clientWidth || 1024;
        var vh = (window.visualViewport && window.visualViewport.height) || window.innerHeight || document.documentElement.clientHeight || 768;
        var isMobileUA = /iPhone|iPad|iPod|Android|Mobile|Tablet/i.test(ua);
        var isCoarse = Boolean(window.matchMedia && window.matchMedia("(pointer: coarse)").matches);
        var isTouch = Boolean(isIOS || isMobileUA || isCoarse);
        var dpr = Number(window.devicePixelRatio || 1);
        var safeTop = readCssPxVar("--sat");
        var safeBottom = readCssPxVar("--sab");
        var safeLeft = readCssPxVar("--sal");
        var safeRight = readCssPxVar("--sar");
        // Guarantee a bottom home-indicator safety floor on iOS Safari even when WebKit reports 0px
        if (isIOS && safeBottom < 20) {
          safeBottom = 24;
        }
        return JSON.stringify({
          w: Math.round(vw),
          h: Math.round(vh),
          touch: isTouch,
          ios: isIOS,
          dpr: dpr,
          safeTop: safeTop,
          safeBottom: safeBottom,
          safeLeft: safeLeft,
          safeRight: safeRight
        });
      } catch (_) {
        return JSON.stringify({
          w: 1024, h: 768, touch: false, ios: false, dpr: 1,
          safeTop: 0, safeBottom: 0, safeLeft: 0, safeRight: 0
        });
      }
    }
  };
})();
