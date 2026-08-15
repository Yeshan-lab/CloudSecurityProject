/* ==========================================================================
   Cloud Security Baseline Framework for SMBs — Interactions
   ========================================================================== */
(function () {
  "use strict";

  var reduceMotion = window.matchMedia("(prefers-reduced-motion: reduce)").matches;

  /* ---------- Sticky nav shadow ---------- */
  var nav = document.getElementById("siteNav");
  function onScrollNav() {
    if (window.scrollY > 12) nav.classList.add("scrolled");
    else nav.classList.remove("scrolled");
  }
  onScrollNav();
  window.addEventListener("scroll", onScrollNav, { passive: true });

  /* ---------- Mobile nav toggle ---------- */
  var navToggle = document.getElementById("navToggle");
  var navLinks = document.getElementById("navLinks");
  navToggle.addEventListener("click", function () {
    var isOpen = navLinks.classList.toggle("open");
    navToggle.setAttribute("aria-expanded", isOpen ? "true" : "false");
  });
  navLinks.querySelectorAll("a").forEach(function (link) {
    link.addEventListener("click", function () {
      navLinks.classList.remove("open");
      navToggle.setAttribute("aria-expanded", "false");
    });
  });

  /* ---------- Active section highlighting ---------- */
  var sections = Array.prototype.slice.call(document.querySelectorAll("main section[id]"));
  var navAnchors = Array.prototype.slice.call(document.querySelectorAll(".nav-link"));

  if ("IntersectionObserver" in window && sections.length) {
    var navObserver = new IntersectionObserver(
      function (entries) {
        entries.forEach(function (entry) {
          if (entry.isIntersecting) {
            var id = entry.target.getAttribute("id");
            navAnchors.forEach(function (a) {
              a.classList.toggle("active", a.getAttribute("href") === "#" + id);
            });
          }
        });
      },
      { rootMargin: "-45% 0px -50% 0px", threshold: 0 }
    );
    sections.forEach(function (s) { navObserver.observe(s); });
  }

  /* ---------- Scroll reveal ---------- */
  var revealEls = Array.prototype.slice.call(document.querySelectorAll(".reveal"));
  if ("IntersectionObserver" in window && !reduceMotion) {
    var revealObserver = new IntersectionObserver(
      function (entries, obs) {
        entries.forEach(function (entry) {
          if (entry.isIntersecting) {
            entry.target.classList.add("in-view");
            obs.unobserve(entry.target);
          }
        });
      },
      { threshold: 0.12, rootMargin: "0px 0px -60px 0px" }
    );
    revealEls.forEach(function (el) { revealObserver.observe(el); });
  } else {
    revealEls.forEach(function (el) { el.classList.add("in-view"); });
  }

  /* ---------- Staggered card delays ---------- */
  document.querySelectorAll(".controls-grid, .status-grid, .tech-grid").forEach(function (grid) {
    Array.prototype.forEach.call(grid.children, function (child, i) {
      child.style.setProperty("--i", i);
    });
  });

  /* ---------- Live system clock (UTC) ---------- */
  var clockValue = document.getElementById("clockValue");
  function pad(n) { return n < 10 ? "0" + n : String(n); }
  function tickClock() {
    var now = new Date();
    clockValue.textContent =
      pad(now.getUTCHours()) + ":" + pad(now.getUTCMinutes()) + ":" + pad(now.getUTCSeconds());
  }
  if (clockValue) {
    tickClock();
    setInterval(tickClock, 1000);
  }

  /* ---------- Terminal typewriter ---------- */
  var terminalBody = document.getElementById("terminalBody");
  var terminalLines = [
    { text: "$ terraform init", cls: "t-line-cmd" },
    { text: "Initializing provider plugins...", cls: "t-line-dim" },
    { text: "Terraform has been successfully initialized!", cls: "t-line-ok" },
    { text: "", cls: "" },
    { text: "$ terraform apply", cls: "t-line-cmd" },
    { text: "aws_vpc.baseline: Creation complete", cls: "t-line-dim" },
    { text: "aws_internet_gateway.igw: Creation complete", cls: "t-line-dim" },
    { text: "aws_subnet.public: Creation complete", cls: "t-line-dim" },
    { text: "aws_iam_role.least_privilege: Creation complete", cls: "t-line-dim" },
    { text: "aws_s3_bucket.secure_storage: Creation complete", cls: "t-line-dim" },
    { text: "aws_s3_bucket_versioning.secure_storage: Creation complete", cls: "t-line-dim" },
    { text: "aws_cloudtrail.baseline: Creation complete", cls: "t-line-dim" },
    { text: "aws_flow_log.vpc: Creation complete", cls: "t-line-dim" },
    { text: "aws_instance.hardened_ec2: Creation complete", cls: "t-line-dim" },
    { text: "", cls: "" },
    { text: "Apply complete! Resources: 24 added, 0 changed, 0 destroyed.", cls: "t-line-ok" }
  ];

  function renderStaticTerminal() {
    var html = terminalLines
      .map(function (l) {
        var safe = l.text.replace(/&/g, "&amp;").replace(/</g, "&lt;");
        return l.cls ? '<span class="' + l.cls + '">' + safe + "</span>" : safe;
      })
      .join("\n");
    terminalBody.innerHTML = html + '<span class="terminal-cursor"></span>';
  }

  function typeTerminal() {
    if (!terminalBody) return;
    terminalBody.innerHTML = "";
    var lineIndex = 0;
    var charIndex = 0;
    var buffer = document.createElement("div");
    terminalBody.appendChild(buffer);

    function step() {
      if (lineIndex >= terminalLines.length) {
        var cursor = document.createElement("span");
        cursor.className = "terminal-cursor";
        terminalBody.appendChild(cursor);
        setTimeout(typeTerminal, 9000); // restart ambient loop
        return;
      }
      var line = terminalLines[lineIndex];
      if (charIndex === 0) {
        buffer = document.createElement("span");
        if (line.cls) buffer.className = line.cls;
        terminalBody.appendChild(buffer);
      }
      if (charIndex < line.text.length) {
        buffer.textContent += line.text.charAt(charIndex);
        charIndex++;
        setTimeout(step, line.cls === "t-line-cmd" ? 32 : 8);
      } else {
        terminalBody.appendChild(document.createTextNode("\n"));
        lineIndex++;
        charIndex = 0;
        setTimeout(step, line.text === "" ? 60 : 130);
      }
    }
    step();
  }

  if (terminalBody) {
    if (reduceMotion) {
      renderStaticTerminal();
    } else {
      typeTerminal();
    }
  }

  /* ---------- Back to top ---------- */
  var backToTop = document.getElementById("backToTop");
  if (backToTop) {
    backToTop.addEventListener("click", function () {
      window.scrollTo({ top: 0, behavior: reduceMotion ? "auto" : "smooth" });
    });
  }
})();
