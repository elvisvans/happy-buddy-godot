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

  function pickVoice(isZh, dialect) {
    if (!window.speechSynthesis) return null;
    var voices = window.speechSynthesis.getVoices() || [];
    if (!voices.length) return null;
    if (isZh) {
      var wantYue = dialect === "cantonese";
      var prefs = wantYue
        ? ["zh-hk", "yue", "zh_hk", "zh-tw", "zh-cn", "zh"]
        : ["zh-tw", "zh-cn", "zh_tw", "zh_cn", "cmn", "zh"];
      for (var i = 0; i < prefs.length; i++) {
        var p = prefs[i];
        var hit = voices.find(function (v) {
          return (v.lang || "").toLowerCase().indexOf(p) === 0;
        });
        if (hit) return hit;
      }
      return voices.find(function (v) { return (v.lang || "").toLowerCase().indexOf("zh") >= 0; }) || null;
    }
    var enVoices = voices.filter(function (v) {
      return (v.lang || "").toLowerCase().indexOf("en") === 0;
    });
    if (!enVoices.length) return null;
    var femaleHints = ["samantha", "karen", "moira", "tessa", "victoria", "zira", "jenny", "aria", "sara", "female", "google us english"];
    for (var j = 0; j < femaleHints.length; j++) {
      var h = femaleHints[j];
      var fv = enVoices.find(function (v) {
        return (v.name || "").toLowerCase().indexOf(h) >= 0;
      });
      if (fv) return fv;
    }
    return enVoices[0];
  }

  window.hbSpeech = {
    cancel: function () {
      try {
        if (window.speechSynthesis) window.speechSynthesis.cancel();
      } catch (_) {}
    },
    speak: function (segmentsJson, dialect, voicePreset) {
      try {
        if (!window.speechSynthesis) return;
        window.speechSynthesis.cancel();
        var segments = JSON.parse(segmentsJson || "[]");
        if (!Array.isArray(segments) || !segments.length) return;
        var pitch = 1.25;
        var rate = 0.88;
        if (voicePreset === "kid") { pitch = 1.45; rate = 0.86; }
        else if (voicePreset === "soft") { pitch = 1.1; rate = 0.82; }
        else if (voicePreset === "normal") { pitch = 1.0; rate = 0.95; }

        segments.forEach(function (seg) {
          if (!seg || !seg.text) return;
          var u = new SpeechSynthesisUtterance(String(seg.text));
          var isZh = Boolean(seg.zh);
          u.lang = isZh ? (dialect === "cantonese" ? "zh-HK" : "zh-TW") : "en-US";
          u.pitch = isZh ? Math.min(1.25, pitch) : pitch;
          u.rate = isZh ? 0.9 : rate;
          var v = pickVoice(isZh, dialect);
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
})();
