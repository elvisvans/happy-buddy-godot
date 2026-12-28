/* Chacha's Happy Buddy (Godot Web) — iPad Safari Audio, TTS & Storage Bridge */
(function () {
  "use strict";

  var audioEl = null;
  var currentSrc = "";
  var unlocked = false;

  function ensureAudio() {
    if (!audioEl) {
      audioEl = document.createElement("audio");
      audioEl.setAttribute("playsinline", "");
      audioEl.setAttribute("webkit-playsinline", "");
      audioEl.preload = "auto";
      audioEl.loop = true;
      audioEl.volume = 0.45;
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

  function unlockAll() {
    if (unlocked) return;
    unlocked = true;
    try {
      ensureAudio();
      if (window.speechSynthesis) {
        window.speechSynthesis.getVoices();
      }
    } catch (_) {}
  }

  ["touchstart", "pointerdown", "click"].forEach(function (ev) {
    window.addEventListener(ev, unlockAll, { passive: true, once: true });
  });

  window.hbAudio = {
    play: function (src, loop, vol) {
      try {
        var el = ensureAudio();
        el.loop = loop !== false;
        el.volume = typeof vol === "number" ? Math.max(0, Math.min(1, vol)) : 0.45;
        if (currentSrc !== src) {
          currentSrc = src;
          el.src = encodeURI(src);
        }
        var p = el.play();
        if (p && typeof p.catch === "function") {
          p.catch(function () {});
        }
        return true;
      } catch (_) {
        return false;
      }
    },
    stop: function () {
      try {
        if (audioEl) {
          audioEl.pause();
          audioEl.currentTime = 0;
        }
      } catch (_) {}
    },
    pause: function () {
      try {
        if (audioEl) audioEl.pause();
      } catch (_) {}
    },
    setVolume: function (vol) {
      try {
        if (audioEl) audioEl.volume = Math.max(0, Math.min(1, Number(vol) || 0.45));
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
    "natasha", "eva", "allison", "ava", "nicky", "kathy", "female"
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
      : ((window.speechSynthesis && window.speechSynthesis.getVoices()) || []);
    if (!voices || !voices.length) return null;

    var profile = getBuddyProfile(buddyId);
    var buddyIdx = Math.max(0, BUDDY_ORDER.indexOf(profile.id));

    // Step 1: Broad language match
    var langPool = voices.filter(function (v) {
      if (!v) return false;
      var lang = normalizeLang(v);
      if (isZh) {
        return lang.indexOf("zh") === 0 || lang.indexOf("yue") === 0 || lang.indexOf("cmn") === 0;
      }
      return lang.indexOf("en") === 0;
    });
    if (!langPool.length) return null;

    // Step 2: Strict male exclusion BEFORE sub-dialect priority
    var nonMale = langPool.filter(function (v) {
      return !isMaleVoice(v);
    });
    if (!nonMale.length) return null;

    // Step 3: Sub-dialect ranking on non-male pool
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
      // 3a. Buddy preferred female voice hints in priority order
      for (var p = 0; p < prefs.length; p++) {
        var prefMatches = bucket.filter(function (v) {
          return voiceMatchesHint(v, prefs[p]);
        });
        if (prefMatches.length) {
          return prefMatches[buddyIdx % prefMatches.length];
        }
      }
      // 3b. Remaining general female-hinted voices (rotate by buddy index)
      var femaleMatches = bucket.filter(function (v) {
        for (var g = 0; g < generalHints.length; g++) {
          if (voiceMatchesHint(v, generalHints[g])) return true;
        }
        return false;
      });
      if (femaleMatches.length) {
        return femaleMatches[buddyIdx % femaleMatches.length];
      }
      // 3c. Any remaining non-male voice in this sub-dialect bucket
      if (bucket.length) {
        return bucket[buddyIdx % bucket.length];
      }
    }

    return null;
  }

  window.hbSpeech = {
    BUDDY_PROFILES: BUDDY_PROFILES,
    isMaleVoice: isMaleVoice,
    getBuddyProfile: getBuddyProfile,
    pickFemaleVoice: pickFemaleVoice,
    cancel: function () {
      try {
        if (window.speechSynthesis) window.speechSynthesis.cancel();
      } catch (_) {}
    },
    speak: function (segmentsJson, dialect, voicePresetOrBuddyId) {
      try {
        if (!window.speechSynthesis) return;
        window.speechSynthesis.cancel();
        var segments = JSON.parse(segmentsJson || "[]");
        if (!Array.isArray(segments) || !segments.length) return;

        var key = String(voicePresetOrBuddyId || "").toLowerCase();
        var profile = BUDDY_PROFILES[key] || LEGACY_PRESETS[key] || BUDDY_PROFILES.bunny;
        var buddyId = profile.id || "bunny";

        segments.forEach(function (seg) {
          if (!seg || !seg.text) return;
          var u = new SpeechSynthesisUtterance(String(seg.text));
          var isZh = Boolean(seg.zh);
          u.lang = isZh ? (dialect === "cantonese" ? "zh-HK" : "zh-TW") : "en-US";
          u.pitch = isZh ? profile.zhPitch : profile.enPitch;
          u.rate = isZh ? profile.zhRate : profile.enRate;
          var v = pickFemaleVoice(isZh, dialect, buddyId);
          if (v) u.voice = v;
          window.speechSynthesis.speak(u);
        });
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

  window.hbViewport = {
    info: function () {
      try {
        var vw = (window.visualViewport && window.visualViewport.width) || window.innerWidth || document.documentElement.clientWidth || 1024;
        var vh = (window.visualViewport && window.visualViewport.height) || window.innerHeight || document.documentElement.clientHeight || 768;
        var ua = String(navigator.userAgent || "");
        var isIOS = /iPhone|iPad|iPod/i.test(ua) || (navigator.platform === "MacIntel" && Number(navigator.maxTouchPoints || 0) > 1);
        var isMobileUA = /iPhone|iPad|iPod|Android|Mobile|Tablet/i.test(ua);
        var isCoarse = Boolean(window.matchMedia && window.matchMedia("(pointer: coarse)").matches);
        var isTouch = Boolean(isIOS || isMobileUA || isCoarse);
        var dpr = Number(window.devicePixelRatio || 1);
        return JSON.stringify({
          w: Math.round(vw),
          h: Math.round(vh),
          touch: isTouch,
          ios: isIOS,
          dpr: dpr
        });
      } catch (_) {
        return JSON.stringify({ w: 1024, h: 768, touch: false, ios: false, dpr: 1 });
      }
    }
  };
})();
