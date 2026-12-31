(function () {
  "use strict";

  var ISSUE_BASE = "https://github.com/flechablanca19/BruceITSupportIA/issues/new";

  // Header elevation + mobile navigation
  var header = document.querySelector("header.nav");
  var toggle = document.getElementById("navToggle");
  var links = document.getElementById("navLinks");

  function onScroll() {
    if (!header) return;
    header.classList.toggle("scrolled", window.scrollY > 8);
  }
  window.addEventListener("scroll", onScroll, { passive: true });
  onScroll();

  if (toggle && links) {
    toggle.addEventListener("click", function () {
      var isOpen = links.classList.toggle("open");
      toggle.setAttribute("aria-expanded", isOpen ? "true" : "false");
    });
    links.addEventListener("click", function (event) {
      if (event.target && event.target.closest("a")) {
        links.classList.remove("open");
        toggle.setAttribute("aria-expanded", "false");
      }
    });
    document.addEventListener("keydown", function (event) {
      if (event.key === "Escape" && links.classList.contains("open")) {
        links.classList.remove("open");
        toggle.setAttribute("aria-expanded", "false");
        toggle.focus();
      }
    });
  }

  // Footer year
  var year = document.getElementById("year");
  if (year) year.textContent = String(new Date().getFullYear());

  // Interactive exposure diagnostic (100% client-side, no data leaves the browser)
  var form = document.getElementById("diagnostico-form");
  if (!form) return;

  var submitBtn = document.getElementById("diagSubmit");
  var progressBar = document.getElementById("diagProgressBar");
  var progressText = document.getElementById("diagProgressText");
  var result = document.getElementById("diagResult");
  var resultLevel = document.getElementById("resultLevel");
  var resultScore = document.getElementById("resultScore");
  var resultTitle = document.getElementById("resultTitle");
  var resultText = document.getElementById("resultText");
  var resultLink = document.getElementById("resultLink");
  var copyBtn = document.getElementById("copySummary");
  var copyStatus = document.getElementById("copyStatus");
  var questionNames = ["q1", "q2", "q3", "q4", "q5", "q6"];
  var lastSummary = "";

  function selectedCount() {
    return questionNames.filter(function (name) {
      return form.querySelector('input[name="' + name + '"]:checked');
    }).length;
  }

  function updateProgress() {
    var answered = selectedCount();
    var pct = Math.round((answered / questionNames.length) * 100);
    if (progressBar) progressBar.style.width = pct + "%";
    if (progressText) progressText.textContent = answered + " de " + questionNames.length + " respuestas";
    if (submitBtn) submitBtn.disabled = answered !== questionNames.length;
    if (result) result.hidden = true;
    if (copyStatus) copyStatus.textContent = "";
  }

  function valueOf(name) {
    var checked = form.querySelector('input[name="' + name + '"]:checked');
    return checked ? Number(checked.value) : 0;
  }

  function issueUrl(service) {
    var title = encodeURIComponent("[Solicitud] " + service);
    return ISSUE_BASE + "?template=solicitud-auditoria.yml&title=" + title;
  }

  function calculate() {
    var score = questionNames.reduce(function (sum, name) {
      return sum + valueOf(name);
    }, 0);
    var custom = valueOf("q3");

    var level, primary, complement, explanation;
    if (score >= 8) {
      level = "Exposición alta";
      primary = custom >= 1 ? "Auditoría Completa + Evaluación de Agentes IA" : "Auditoría Completa";
      complement = "Ciber-Soporte mensual";
      explanation =
        "Hay varios frentes abiertos que conviene ordenar con una revisión profunda: código, infraestructura, dependencias y controles de operación.";
    } else if (score >= 4) {
      level = "Exposición media";
      primary = custom === 2 ? "Auditoría Express + Evaluación de Agentes IA" : "Auditoría Express";
      complement = "Ciber-Soporte mensual";
      explanation =
        "Tenés bases o señales de riesgo que justifican una revisión acotada para priorizar quick wins antes de que se conviertan en incidentes o bloqueos comerciales.";
    } else {
      level = "Exposición baja / preventiva";
      primary = custom >= 1 ? "Evaluación de Agentes IA" : "Ciber-Soporte mensual";
      complement = custom === 2 ? "Auditoría Express" : "Taller IA segura";
      explanation =
        "El punto de partida es sano. Lo más útil ahora es sostener la higiene con acompañamiento continuo o capacitar al equipo antes de escalar.";
    }

    if (resultLevel) resultLevel.textContent = level;
    if (resultScore) resultScore.textContent = score + " / 12";
    if (resultTitle) resultTitle.textContent = "Servicio sugerido: " + primary;
    if (resultText) {
      resultText.textContent =
        explanation + " Complemento recomendado: " + complement + ". Los precios y el alcance se solicitan en GitHub.";
    }
    if (resultLink) {
      resultLink.href = issueUrl(primary);
      resultLink.textContent = "Solicitar propuesta para " + primary;
    }
    lastSummary =
      "Diagnóstico rápido — " + level + " (" + score + "/12)\n" +
      "Servicio sugerido: " + primary + "\n" +
      "Complemento: " + complement + "\n" +
      "Nota: resultado orientativo generado en el navegador, sin datos confidenciales.";
    if (result) result.hidden = false;
  }

  form.addEventListener("change", updateProgress);
  form.addEventListener("submit", function (event) {
    event.preventDefault();
    if (selectedCount() !== questionNames.length) return;
    calculate();
    if (result) result.scrollIntoView({ behavior: "smooth", block: "center" });
  });

  if (copyBtn) {
    copyBtn.addEventListener("click", function () {
      if (!lastSummary) return;
      function done() {
        if (copyStatus) copyStatus.textContent = "Resumen copiado. Pegalo en el issue o en tu propuesta.";
      }
      function fallback() {
        var area = document.createElement("textarea");
        area.value = lastSummary;
        area.setAttribute("readonly", "");
        area.style.position = "fixed";
        area.style.opacity = "0";
        document.body.appendChild(area);
        area.select();
        try {
          document.execCommand("copy");
          done();
        } catch (err) {
          if (copyStatus) copyStatus.textContent = "No se pudo copiar automáticamente. Seleccioná el texto del resultado.";
        }
        document.body.removeChild(area);
      }
      if (navigator.clipboard && navigator.clipboard.writeText) {
        navigator.clipboard.writeText(lastSummary).then(done).catch(fallback);
      } else {
        fallback();
      }
    });
  }

  updateProgress();
})();
