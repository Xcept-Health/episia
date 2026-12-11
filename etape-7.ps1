# Episia - etape 7 : CHANGELOG, positionnement du README et nouveau site
# A lancer depuis la racine du depot :  powershell -ExecutionPolicy Bypass -File etape-7.ps1
if (-not (Test-Path 'pyproject.toml')) { 'Lance ce script depuis la racine du depot Episia.'; exit 1 }
if (Test-Path 'CHANGELOG.md') { 'Etape deja appliquee : rien a faire.'; exit 0 }
$utf8 = New-Object System.Text.UTF8Encoding $false
$ok = 0; $bad = 0
$p = (Resolve-Path 'README.md').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
## Overview

Episia is a Python library for epidemiologists, public health researchers, and biostatisticians. It provides a unified, validated set of tools covering the full analytical workflow from raw surveillance data to statistical analysis, epidemic modeling, and automated report generation.

Covering the classical measures of [OpenEpi](https://openepi.com), Episia adds compartmental epidemic models (SIR/SEIR/SEIRD), Monte Carlo sensitivity analysis, and a modern Python API designed to be both approachable and production-grade.
'@
$b = @'
## Overview

Episia is a Python library for field epidemiology. It covers the everyday work of an outbreak investigation or a surveillance unit, from raw surveillance data to measures of association, epidemic models and reports, and it works without a connection. It was born in Ouagadougou, Burkina Faso, where analyses often run on one laptop with an unreliable connection, and is built for that reality wherever it happens.

Covering the classical measures of [OpenEpi](https://openepi.com), Episia adds compartmental epidemic models (SIR/SEIR/SEIRD), Monte Carlo sensitivity analysis, and a modern Python API designed to be both approachable and production-grade.
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : README.md" }
$p = (Resolve-Path 'README.md').Path
$t = [IO.File]::ReadAllText($p).Replace("`r`n", "`n")
$a = @'
**Designed for:**

- Field epidemiologists and biostatisticians working in resource-limited settings
- Public health researchers in Africa and around the world
- Students and academics in epidemiology and biostatistics
- Developers building health analytics applications

**Key properties:**
'@
$b = @'
**Designed for:**

- Surveillance and outbreak teams: epidemiologists in ministries of health, district teams, NGOs and field missions
- Teachers and trainees in field epidemiology training programmes and public health schools
- Public health data teams who already work in Python and want epidemiological measures and DHIS2 data in their pipelines

**Key properties:**
'@
$a = $a.Replace("`r`n", "`n"); $b = $b.Replace("`r`n", "`n")
if ($t.Contains($a)) { [IO.File]::WriteAllText($p, $t.Replace($a, $b), $utf8); $ok++ } else { $bad++; "NON TROUVE : README.md" }
$p = Join-Path (Get-Location) 'CHANGELOG.md'
$b = @'
# Changelog

All notable changes to Episia are listed here. Episia follows
[semantic versioning](https://semver.org); until 1.0.0, minor versions may
change the API.

## 0.1.4 (2026-12-11)

This release addresses the pyOpenSci review
([pyOpenSci/software-submission#317](https://github.com/pyOpenSci/software-submission/issues/317),
issues #12 to #23). Several results were wrong in 0.1.3; if you used the
functions below, please rerun your analyses.

### Fixed: statistical results

- **Clopper-Pearson** interval at 0 and n successes; `proportion_ci` no longer
  falls back silently to Wilson for an unknown method name (`"exact"` and
  `"clopper-pearson"` are accepted) (#14, #15).
- **Risk ratio and odds ratio**: the `"exact"` odds-ratio interval is now the
  exact conditional interval (it was Woolf's), the `"score"` risk-ratio interval
  is the Miettinen-Nurminen interval and uses the confidence level, p-values
  come from the Wald test instead of being rebuilt from the interval, and a zero
  cell gives a finite corrected interval instead of (inf, inf) (#14, #15).
- **Mantel-Haenszel**: pooled risk ratio (wrong cell layout), pooled risk
  difference (wrong scale), Robins-Greenland-Breslow interval for the odds ratio,
  Greenland-Robins intervals for the risk ratio and risk difference, a real
  Breslow-Day test (it ran Woolf's test), and no crash on zero cells (#13).
- **Logistic regression**: the Newton method had a sign error and diverged;
  convergence flags are now correct and a warning is raised when the fit does
  not converge (#14).
- **Likelihood-ratio intervals** when LR+ < 1 or LR- > 1, the **Fleiss**
  continuity correction, and the **Yates** correction, now capped as in R and
  SciPy (#14).
- **`final_size`** counts everyone infected (including the deaths in SEIRD and
  people still infectious), simulations default to 365 days instead of 160,
  and a warning is raised when the epidemic is still going at the end of a run
  (#16).
- **Calibration** can fit weekly case counts (`"incidence"`) instead of
  comparing them with the number of people infectious (#16).
- **`reproductive_number(method="cori")`** is now the Cori et al. (2013)
  estimator (it was a moving average of I_t / I_t-1) (#23).
- p-values use the survival function, so very small p-values are no longer
  rounded to 0 (#23).

### Fixed: data, alerts, reports and plots

- The CSV loader keeps case counts numeric (they became categorical or
  unsigned 8-bit integers) and keeps missing values for `clean()` (#17).
- The endemic channel uses weekly totals instead of individual rows, and
  `completeness()` no longer drops the last period (#18).
- HTML reports embed plotly.js and work offline; risk and odds ratio reports
  show their summary and figure (#19).
- The forest plot accepts Mantel-Haenszel and regression results and draws
  estimates and intervals on the same scale; the Plotly contingency plot and
  the animated ROC curve no longer crash; `set_theme()` applies to Episia's
  figures; Matplotlib settings are restored after each plot (#21).
- `import episia` no longer forces the Plotly browser renderer on headless
  machines; `python -m episia` writes plain text when redirected; `n_jobs` is
  honoured with `verbose=True`; `from episia import *` works (#23).

### Documentation and validation

- New validation notebook (`examples/validation.ipynb`) comparing Episia with
  statsmodels, SciPy, R and analytic results; the same comparisons run as tests
  (`tests/unit/test_reference_values.py`). The README and paper describe what is
  actually checked (#12).
- The `epi` API has real signatures and docstrings; the 2x2 layout
  (a = exposed cases, b = unexposed cases, c = exposed non-cases,
  d = unexposed non-cases) is stated next to the examples (#22).
- Every documentation example runs, and CI checks them on every change, as well
  as the docstring examples (#22).
- Paper: corrected vaccine-efficacy example (86.2%), references and DOIs (#22).
- Messages and plot labels in English; DHIS2 example identifiers labelled as
  coming from the DHIS2 demo database (#23).

### Packaging and project

- Metadata in `pyproject.toml`; Python 3.10 to 3.14; scikit-learn and
  statsmodels are core dependencies; dependency floors match the code (#20).
- CI tests Python 3.10 to 3.14 and the oldest supported dependencies; black and
  flake8 are enforced; mypy runs as an informative check (#20, #23).
- The source distribution includes the tests, docs and examples; the empty
  `simulation` and `compatibility` placeholders are no longer shipped; built
  documentation removed from the repository (#23).
- Valid `CITATION.cff`, Zenodo concept DOI, dynamic badges, completed
  `CONTRIBUTING.md` (#23).

## 0.1.3 (2026-06-09)

See the [GitHub release](https://github.com/Xcept-Health/episia/releases/tag/v0.1.3).
'@
if (Test-Path $p) { $bad++; "EXISTE DEJA : CHANGELOG.md" } else { [IO.File]::WriteAllText($p, $b.Replace("`r`n", "`n") + "`n", $utf8); $ok++ }
if (Test-Path 'docs/index.html') { Remove-Item 'docs/index.html'; $ok++ } else { $bad++; 'INTROUVABLE : docs/index.html' }
$p = Join-Path (Get-Location) 'docs/index.html'
$b = @'
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <meta name="google-site-verification" content="rLYcnEX4tC27L9R8HP97bcyCUuqN9OMfPPQ5QylapKY" />
  <title>Episia: field epidemiology in Python</title>
  <meta name="description" content="Open-source Python library for field epidemiology: measures of association, surveillance alerts, epidemic models, DHIS2 import and offline reports, checked against statsmodels, SciPy and R. Try it in your browser.">
  <meta name="theme-color" content="#000000" id="theme-color">
  <meta property="og:title" content="Episia: field epidemiology in Python">
  <meta property="og:description" content="Measures of association, surveillance alerts, epidemic models and offline reports in one Python library. Try it in your browser, nothing to install.">
  <meta property="og:url" content="https://xcept-health.github.io/episia">
  <meta property="og:type" content="website">
  <link rel="icon" href="data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 100 100'%3E%3Crect width='100' height='100' rx='22' fill='%23000'/%3E%3Cpath d='M70 18H50a32 32 0 0 0 0 64h8' fill='none' stroke='%23fff' stroke-width='8' stroke-linecap='round'/%3E%3Cpath d='M38 42h26M38 58h18' stroke='%23fff' stroke-width='8' stroke-linecap='round'/%3E%3Ccircle cx='69' cy='78' r='6' fill='none' stroke='%23E8692C' stroke-width='4.5'/%3E%3C/svg%3E">
  <link rel="preconnect" href="https://fonts.googleapis.com">
  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
  <link href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;500;600;700&family=JetBrains+Mono:wght@400;500&display=swap" rel="stylesheet">
  <script>
    try { var s = localStorage.getItem("episia-theme"); } catch (e) {}
    document.documentElement.dataset.theme = s || (matchMedia("(prefers-color-scheme: light)").matches ? "light" : "dark");
  </script>
  <style>
    :root {
      color-scheme: dark;
      --black: #000000;          /* page background */
      --white: #ffffff;          /* ink: headings, primary button */
      --tint: 255, 255, 255;     /* glass, lines and washes */
      --sink: 0, 0, 0;           /* recessed wells */
      --ember: #e8692c;
      --ember-ink: #f07a40;
      --text: #f2f2f2;
      --body: #c7c7c7;
      --code: #e4e4e4;
      --muted: #a1a1a1;
      --faint: #767676;
      --line: rgba(var(--tint), 0.09);
      --glass: rgba(var(--tint), 0.045);
      --glass-edge: rgba(var(--tint), 0.12);
      --bar: 10, 10, 10;
      --ok: #7ccf9a;
      --err: #ff8a7a;
      --kw: #f0915e; --str: #a8d8a8; --num: #e6c07b; --com: #7a7a7a; --fn: #ffffff;

      --font: "Outfit", system-ui, -apple-system, "Segoe UI", sans-serif;
      --mono: "JetBrains Mono", ui-monospace, "SFMono-Regular", Consolas, monospace;
      --radius-xl: 32px;
      --radius-lg: 22px;
      --radius-md: 14px;
      --gutter: clamp(16px, 4vw, 48px);
      --ease: cubic-bezier(.2, .7, .2, 1);
    }
    @media (prefers-color-scheme: light) {
      :root:not([data-theme="dark"]) {
      color-scheme: light;
        --black: #f6f5f3;
        --white: #0b0b0b;
        --tint: 0, 0, 0;
        --sink: 255, 255, 255;
        --ember-ink: #b8481a;
        --text: #171717;
        --body: #3b3b3b;
        --code: #1f1f1f;
        --muted: #555555;
        --faint: #6f6f6f;
        --line: rgba(0, 0, 0, 0.09);
        --glass: rgba(255, 255, 255, 0.62);
        --glass-edge: rgba(0, 0, 0, 0.09);
        --bar: 250, 249, 247;
        --ok: #1f7a43;
        --err: #b42318;
        --kw: #b8481a; --str: #2f7a3a; --num: #8a5a00; --com: #8a8a8a; --fn: #000000;
      }
    }
    :root[data-theme="light"] {
      color-scheme: light;
      --black: #f6f5f3;
      --white: #0b0b0b;
      --tint: 0, 0, 0;
      --sink: 255, 255, 255;
      --ember-ink: #b8481a;
      --text: #171717;
      --body: #3b3b3b;
      --code: #1f1f1f;
      --muted: #555555;
      --faint: #6f6f6f;
      --line: rgba(0, 0, 0, 0.09);
      --glass: rgba(255, 255, 255, 0.62);
      --glass-edge: rgba(0, 0, 0, 0.09);
      --bar: 250, 249, 247;
      --ok: #1f7a43;
      --err: #b42318;
      --kw: #b8481a; --str: #2f7a3a; --num: #8a5a00; --com: #8a8a8a; --fn: #000000;
    }
    *, *::before, *::after { box-sizing: border-box; }
    html { -webkit-text-size-adjust: 100%; scroll-behavior: smooth; scroll-padding-top: 88px; }
    body {
      margin: 0; background: var(--black); color: var(--text);
      font-family: var(--font); font-weight: 300; font-size: 1.125rem; line-height: 1.6;
      overflow-x: hidden;
      transition: background-color .35s ease, color .35s ease;
    }
    a { color: var(--white); transition: color .2s; text-underline-offset: 4px; text-decoration-thickness: 1px; text-decoration-color: rgba(var(--tint),.35); transition: text-decoration-color .2s; }
    a:hover { text-decoration-color: var(--ember); }
    :focus-visible { outline: 2px solid var(--ember); outline-offset: 3px; border-radius: 8px; }
    code, pre, textarea { font-family: var(--mono); }
    p code, li code { font-size: .86em; background: rgba(var(--tint),.07); padding: .1em .4em; border-radius: 6px; }
    .wrap { max-width: 1160px; margin: 0 auto; padding: 0 var(--gutter); }
    .sr { position: absolute; width: 1px; height: 1px; overflow: hidden; clip: rect(0 0 0 0); white-space: nowrap; }

    /* Ambient light: two soft glows that drift with scroll (parallax) */
    .ambient { position: fixed; inset: 0; pointer-events: none; z-index: 0; overflow: hidden; }
    .glow { position: absolute; border-radius: 50%; filter: blur(90px); will-change: transform; }
    .glow.a { width: 620px; height: 620px; left: -160px; top: -180px; background: radial-gradient(circle, rgba(232,105,44,.22), transparent 65%); }
    :root[data-theme="light"] .glow.a { opacity: .7; }
    .glow.b { width: 720px; height: 720px; right: -260px; top: 38vh; background: radial-gradient(circle, rgba(var(--tint),.07), transparent 65%); }
    .grain { position: absolute; inset: 0; opacity: .05; background-image: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='120' height='120'%3E%3Cfilter id='n'%3E%3CfeTurbulence baseFrequency='.9' numOctaves='2'/%3E%3C/filter%3E%3Crect width='120' height='120' filter='url(%23n)'/%3E%3C/svg%3E"); }
    main, header, footer { position: relative; z-index: 1; }

    /* Glass header */
    .top {
      position: sticky; top: 12px; z-index: 20; margin: 12px auto 0; max-width: 1160px;
      padding: 0 var(--gutter);
    }
    .bar {
      display: flex; align-items: center; justify-content: space-between; gap: 16px;
      padding: 10px 10px 10px 18px; border-radius: 999px;
      background: rgba(var(--bar),.55); border: 1px solid var(--glass-edge);
      backdrop-filter: blur(18px) saturate(140%); -webkit-backdrop-filter: blur(18px) saturate(140%);
      transition: background .3s, box-shadow .3s;
    }
    .bar.scrolled { background: rgba(var(--bar),.82); box-shadow: 0 10px 40px rgba(0,0,0,.18); }
    .brand { display: inline-flex; align-items: center; gap: 10px; color: var(--white); text-decoration: none; }
    .brand svg { width: 30px; height: 30px; color: var(--white); }
    .brand b { font-weight: 600; letter-spacing: .1em; font-size: 1rem; }
    .bar nav { display: flex; align-items: center; gap: 4px; }
    .bar nav a { color: var(--text); text-decoration: none; font-size: .98rem; font-weight: 400; padding: 8px 14px; border-radius: 999px; transition: background .2s; }
    .bar nav a:hover { background: rgba(var(--tint),.07); }
    @media (max-width: 760px) { .bar nav .opt { display: none; } }
    @media (max-width: 420px) { .bar nav .gh { display: none; } .stage-head span { display: none; } }
    @media (max-width: 640px) { #seir text { font-size: 22px; } }

    .theme { position: relative; width: 40px; height: 40px; border-radius: 50%; border: 1px solid var(--line); background: transparent; color: var(--white); cursor: pointer; display: grid; place-items: center; transition: background .2s, transform .3s var(--ease); }
    .theme:hover { background: rgba(var(--tint),.07); }
    .theme:active { transform: rotate(-25deg) scale(.94); }
    .theme svg { position: absolute; width: 19px; height: 19px; transition: opacity .3s, transform .45s var(--ease); }
    .theme .sun { opacity: 0; transform: rotate(-90deg) scale(.6); }
    :root[data-theme="light"] .theme .sun { opacity: 1; transform: none; }
    :root[data-theme="light"] .theme .moon { opacity: 0; transform: rotate(90deg) scale(.6); }
    .btn {
      display: inline-flex; align-items: center; justify-content: center; gap: 10px;
      min-height: 48px; padding: 0 24px; border-radius: 999px; border: 1px solid transparent;
      font: inherit; font-size: 1rem; font-weight: 500; text-decoration: none; cursor: pointer;
      transition: transform .18s var(--ease), background .2s, border-color .2s, box-shadow .2s;
    }
    .btn:active { transform: scale(.97); }
    .btn.primary { background: var(--white); color: var(--black); }
    .btn.primary:hover { box-shadow: 0 0 0 6px rgba(var(--tint),.08); }
    .btn.ghost { background: var(--glass); color: var(--white); border-color: var(--glass-edge); backdrop-filter: blur(10px); }
    .btn.ghost:hover { border-color: rgba(var(--tint),.3); }
    .btn.small { white-space: nowrap; min-height: 40px; padding: 0 18px; font-size: .95rem; }
    .btn[disabled] { opacity: .55; cursor: progress; }

    /* Hero */
    .hero { padding: clamp(72px, 11vw, 150px) 0 clamp(56px, 8vw, 96px); }
    .hero-grid { display: grid; grid-template-columns: 1.05fr .95fr; gap: clamp(28px, 5vw, 72px); align-items: center; }
    @media (max-width: 900px) { .hero-grid { grid-template-columns: 1fr; } }
    .status {
      display: inline-flex; align-items: center; gap: 10px; padding: 6px 14px 6px 8px; border-radius: 999px;
      background: var(--glass); border: 1px solid var(--glass-edge); font-size: .92rem; color: var(--muted);
      text-decoration: none; margin-bottom: 28px;
    }
    .status .dot { width: 22px; height: 22px; border-radius: 50%; border: 3px solid var(--ember); flex: none; }
    .status:hover { color: var(--white); }
    h1 {
      font-weight: 600; font-size: clamp(2.8rem, 6.4vw, 5.2rem); line-height: 1; letter-spacing: -.035em;
      margin: 0 0 26px; max-width: 11ch;
    }
    .hero p.sub { color: var(--body); font-size: clamp(1.1rem, 1.6vw, 1.3rem); max-width: 44ch; margin: 0 0 34px; }
    .cta-row { display: flex; flex-wrap: wrap; gap: 12px; align-items: center; margin-bottom: 26px; }
    .install {
      display: inline-flex; align-items: center; gap: 14px; padding: 6px 6px 6px 20px; border-radius: 999px;
      background: rgba(var(--tint),.04); border: 1px solid var(--line); font-family: var(--mono); font-size: .92rem;
    }
    .install span::before { content: "$ "; color: var(--faint); }
    .install button { font: inherit; font-family: var(--font); font-size: .88rem; font-weight: 500; color: var(--white); background: rgba(var(--tint),.08); border: 0; border-radius: 999px; padding: 8px 14px; cursor: pointer; min-width: 74px; transition: background .2s; }
    .install button:hover { background: rgba(var(--tint),.16); }

    .stage {
      position: relative; border-radius: var(--radius-xl); padding: 26px 26px 18px;
      background: var(--glass); border: 1px solid var(--glass-edge);
      backdrop-filter: blur(22px) saturate(140%); -webkit-backdrop-filter: blur(22px) saturate(140%);
      box-shadow: 0 30px 80px rgba(0,0,0,.28), inset 0 1px 0 rgba(var(--tint),.06);
      will-change: transform;
    }
    .stage-head { display: flex; justify-content: space-between; align-items: baseline; gap: 12px; margin-bottom: 6px; }
    .stage-head strong { font-weight: 500; }
    .stage-head span { color: var(--faint); font-size: .9rem; }
    .curve { width: 100%; height: auto; display: block; color: var(--white); }
    .curve .axis { stroke: rgba(var(--tint),.1); stroke-width: 1.2; }
    .curve .line { fill: none; stroke: var(--white); stroke-width: 7; stroke-linecap: round; stroke-linejoin: round; }
    .curve .shade { fill: url(#shade); }
    .curve .ring { fill: var(--black); stroke: var(--ember); stroke-width: 5; }
    .curve text { fill: var(--faint); font-family: var(--font); font-size: 13px; }
    .stage-foot { display: grid; grid-template-columns: repeat(3, 1fr); gap: 10px; margin-top: 10px; }
    .metric { padding: 12px 14px; border-radius: var(--radius-md); background: rgba(var(--sink),.35); border: 1px solid var(--line); }
    .metric b { display: block; font-weight: 500; font-size: 1.35rem; letter-spacing: -.01em; font-variant-numeric: tabular-nums; }
    .metric span { color: var(--faint); font-size: .85rem; }

    .trust { display: flex; flex-wrap: wrap; gap: 12px 34px; color: var(--muted); font-size: .98rem; margin-top: clamp(40px, 6vw, 64px); }
    .trust b { color: var(--white); font-weight: 500; }

    /* Sections */
    section { padding: clamp(64px, 8vw, 112px) 0; }
    .head { max-width: 640px; margin-bottom: clamp(36px, 5vw, 56px); }
    h2 { font-weight: 600; font-size: clamp(2rem, 4vw, 3.1rem); letter-spacing: -.03em; line-height: 1.05; margin: 0 0 18px; }
    .head p { color: var(--muted); margin: 0; font-size: 1.15rem; }
    h3 { font-weight: 500; font-size: 1.2rem; margin: 0 0 8px; letter-spacing: -.005em; }

    .panel {
      border-radius: var(--radius-xl); background: var(--glass); border: 1px solid var(--glass-edge);
      backdrop-filter: blur(22px) saturate(140%); -webkit-backdrop-filter: blur(22px) saturate(140%);
      box-shadow: inset 0 1px 0 rgba(var(--tint),.05);
    }

    /* Playground */
    .play { display: grid; grid-template-columns: 340px 1fr; }
    @media (max-width: 900px) { .play { grid-template-columns: 1fr; } }
    .controls { padding: 30px; border-right: 1px solid var(--line); display: grid; gap: 26px; align-content: start; }
    @media (max-width: 900px) { .controls { border-right: 0; border-bottom: 1px solid var(--line); } }
    .field label { display: flex; justify-content: space-between; align-items: baseline; gap: 10px; margin-bottom: 10px; font-size: 1rem; font-weight: 400; }
    .field output { font-variant-numeric: tabular-nums; color: var(--white); font-weight: 500; }
    .field small { display: block; color: var(--faint); font-size: .85rem; margin-top: 6px; line-height: 1.45; }
    input[type=range] { -webkit-appearance: none; appearance: none; width: 100%; height: 28px; background: transparent; cursor: pointer; }
    input[type=range]::-webkit-slider-runnable-track { height: 4px; border-radius: 4px; background: linear-gradient(90deg, var(--white) var(--p, 50%), rgba(var(--tint),.14) var(--p, 50%)); }
    input[type=range]::-moz-range-track { height: 4px; border-radius: 4px; background: rgba(var(--tint),.14); }
    input[type=range]::-moz-range-progress { height: 4px; border-radius: 4px; background: var(--white); }
    input[type=range]::-webkit-slider-thumb { -webkit-appearance: none; width: 22px; height: 22px; margin-top: -9px; border-radius: 50%; background: var(--black); border: 4px solid var(--ember); transition: transform .15s; }
    input[type=range]::-moz-range-thumb { width: 14px; height: 14px; border-radius: 50%; background: var(--black); border: 4px solid var(--ember); }
    input[type=range]:active::-webkit-slider-thumb { transform: scale(1.18); }
    .chart-wrap { padding: 26px 28px 22px; display: grid; gap: 18px; }
    .legend { display: flex; flex-wrap: wrap; gap: 8px 22px; color: var(--muted); font-size: .92rem; }
    .legend i { display: inline-block; width: 18px; height: 3px; border-radius: 3px; vertical-align: middle; margin-right: 8px; background: var(--white); }
    .legend i.base { background: none; border-top: 2px dashed rgba(var(--tint),.4); height: 0; }
    .legend i.exp { background: var(--ember); }
    #seir { width: 100%; height: auto; display: block; }
    #seir .grid line { stroke: rgba(var(--tint),.07); }
    #seir text { fill: var(--faint); font-family: var(--font); font-size: 12px; }
    #seir .I { fill: none; stroke: var(--white); stroke-width: 3.2; stroke-linejoin: round; }
    #seir .Iarea { fill: rgba(var(--tint),.07); }
    #seir .E { fill: none; stroke: var(--ember); stroke-width: 2; opacity: .9; }
    #seir .base { fill: none; stroke: rgba(var(--tint),.4); stroke-width: 1.6; stroke-dasharray: 5 6; }
    #seir .start { stroke: rgba(232,105,44,.5); stroke-width: 1; stroke-dasharray: 3 4; }
    .metrics { display: grid; grid-template-columns: repeat(4, 1fr); gap: 10px; }
    @media (max-width: 640px) { .metrics { grid-template-columns: repeat(2, 1fr); } }
    .snippet { display: flex; gap: 12px; align-items: flex-start; justify-content: space-between; flex-wrap: wrap;
      padding: 14px 16px; border-radius: var(--radius-md); background: rgba(var(--sink),.45); border: 1px solid var(--line); }
    .snippet pre { margin: 0; font-size: .85rem; line-height: 1.6; white-space: pre-wrap; color: var(--code); flex: 1; min-width: 260px; }
    .note { color: var(--faint); font-size: .88rem; margin: 0; }

    /* Python in the browser */
    .ide { display: grid; grid-template-columns: 1.3fr .7fr; }
    @media (max-width: 900px) { .ide { grid-template-columns: 1fr; } }
    .ide-left { border-right: 1px solid var(--line); display: flex; flex-direction: column; min-width: 0; }
    @media (max-width: 900px) { .ide-left { border-right: 0; border-bottom: 1px solid var(--line); } }
    .tabs { display: flex; gap: 6px; padding: 14px 14px 0; flex-wrap: wrap; }
    .tab { font: inherit; font-size: .93rem; color: var(--muted); background: transparent; border: 1px solid transparent; border-radius: 999px; padding: 7px 14px; cursor: pointer; transition: color .2s, background .2s, border-color .2s; }
    .tab:hover { color: var(--white); }
    .tab[aria-selected=true] { color: var(--white); background: rgba(var(--tint),.07); border-color: var(--line); }
    .editor { position: relative; flex: 1; min-height: 450px; }
    .editor textarea, .editor pre {
      position: absolute; inset: 0; margin: 0; border: 0; padding: 18px 22px;
      font-family: var(--mono); font-size: .88rem; line-height: 1.7; tab-size: 4;
      white-space: pre; overflow: auto; letter-spacing: 0; word-spacing: 0;
    }
    .editor pre { pointer-events: none; color: var(--code); overflow: hidden; }
    .editor textarea {
      resize: none; outline: none; background: transparent; color: transparent;
      caret-color: var(--ember); -webkit-text-fill-color: transparent;
    }
    .editor textarea::selection { background: rgba(232,105,44,.3); -webkit-text-fill-color: transparent; }
    .editor:focus-within { box-shadow: inset 0 0 0 1px rgba(232,105,44,.45); }
    .tok-k { color: var(--kw); } .tok-s { color: var(--str); } .tok-n { color: var(--num); }
    .tok-c { color: var(--com); font-style: italic; } .tok-f { color: var(--fn); font-weight: 500; }
    * { scrollbar-width: thin; scrollbar-color: rgba(var(--tint),.22) transparent; }
    ::-webkit-scrollbar { width: 10px; height: 10px; }
    ::-webkit-scrollbar-track { background: transparent; }
    ::-webkit-scrollbar-thumb { background: rgba(var(--tint),.18); border-radius: 10px; border: 3px solid transparent; background-clip: padding-box; }
    ::-webkit-scrollbar-thumb:hover { background-color: rgba(var(--tint),.32); }
    ::-webkit-scrollbar-corner { background: transparent; }
    .run-bar { display: flex; align-items: center; justify-content: space-between; gap: 12px; padding: 12px 14px; border-top: 1px solid var(--line); flex-wrap: wrap; }
    .run-bar .hint { color: var(--faint); font-size: .86rem; }
    .ide-right { display: flex; flex-direction: column; min-width: 0; }
    .out-head { display: flex; align-items: center; justify-content: space-between; gap: 10px; padding: 18px 22px 0; }
    .out-head strong { font-weight: 500; }
    .pill { font-size: .82rem; padding: 4px 10px; border-radius: 999px; border: 1px solid var(--line); color: var(--muted); }
    .pill.ok { color: var(--ok); border-color: rgba(124,207,154,.35); }
    .pill.err { color: var(--err); border-color: rgba(255,138,122,.35); }
    .pill.busy { color: var(--ember); border-color: rgba(232,105,44,.4); }
    .progress { height: 3px; margin: 14px 22px 0; border-radius: 3px; background: rgba(var(--tint),.08); overflow: hidden; }
    .progress i { display: block; height: 100%; width: 0; background: var(--ember); transition: width .5s var(--ease); }
    #out { margin: 0; padding: 16px 22px 8px; font-size: .86rem; line-height: 1.65; white-space: pre-wrap; color: var(--code); min-height: 180px; overflow-x: auto; }
    #out .e { color: var(--err); }
    #out .s { color: var(--faint); }
    #fig { padding: 0 12px 16px; }
    #fig:empty { display: none; }

    /* Capabilities */
    .caps { display: grid; grid-template-columns: repeat(3, 1fr); gap: 18px; }
    @media (max-width: 960px) { .caps { grid-template-columns: repeat(2, 1fr); } }
    @media (max-width: 620px) { .caps { grid-template-columns: 1fr; } }
    .cap { padding: 28px; border-radius: var(--radius-lg); background: var(--glass); border: 1px solid var(--line); transition: border-color .25s, transform .25s var(--ease), background .25s; }
    .cap:hover { border-color: var(--glass-edge); background: rgba(var(--tint),.06); transform: translateY(-3px); }
    .cap svg { width: 34px; height: 34px; margin-bottom: 18px; color: var(--white); }
    .cap p { color: var(--muted); margin: 0; font-size: 1.02rem; }
    .cap.wide { grid-column: span 2; }
    @media (max-width: 620px) { .cap.wide { grid-column: auto; } }

    /* Trust */
    .trust-grid { display: grid; grid-template-columns: .9fr 1.1fr; gap: clamp(28px, 5vw, 64px); align-items: start; }
    @media (max-width: 900px) { .trust-grid { grid-template-columns: 1fr; } }
    .checks { list-style: none; margin: 0; padding: 8px 26px; }
    .checks li { display: grid; grid-template-columns: 1fr auto; gap: 16px; padding: 16px 0; border-bottom: 1px solid var(--line); }
    .checks li:last-child { border-bottom: 0; }
    .checks span:last-child { color: var(--muted); text-align: right; }
    .facts { display: grid; gap: 14px; margin-top: 28px; }
    .fact { display: flex; gap: 14px; align-items: flex-start; }
    .fact .ring { flex: none; width: 16px; height: 16px; margin-top: .35em; border-radius: 50%; border: 3px solid var(--ember); }
    .fact p { margin: 0; color: var(--muted); }
    .fact b { color: var(--white); font-weight: 500; }

    /* Audience */
    .people { display: grid; grid-template-columns: repeat(3, 1fr); gap: 18px; }
    @media (max-width: 900px) { .people { grid-template-columns: 1fr; } }
    .person { padding: 28px; border-top: 1px solid var(--glass-edge); }
    .person p { color: var(--muted); margin: 0; }

    /* Final call to action */
    .final { text-align: center; padding: clamp(56px, 8vw, 96px) var(--gutter); position: relative; overflow: hidden; }
    .final::before { content: ""; position: absolute; left: 50%; top: 100%; width: 900px; height: 520px; transform: translate(-50%, -55%); background: radial-gradient(ellipse, rgba(232,105,44,.28), transparent 62%); filter: blur(30px); pointer-events: none; }
    .final h2 { max-width: 16ch; margin: 0 auto 18px; }
    .final p { color: var(--muted); max-width: 48ch; margin: 0 auto 32px; }
    .final .cta-row { justify-content: center; position: relative; }

    footer { padding: 56px 0 72px; color: var(--faint); font-size: .98rem; border-top: 1px solid var(--line); }
    footer .wrap { display: flex; flex-wrap: wrap; justify-content: space-between; gap: 24px; }
    footer p { margin: 0 0 6px; }
    footer a { color: var(--muted); }
    footer nav { display: flex; gap: 22px; flex-wrap: wrap; }

    /* One reveal for sections, one draw for the hero curve */
    .reveal { opacity: 0; transform: translateY(18px); transition: opacity .8s var(--ease), transform .8s var(--ease); }
    .reveal.in { opacity: 1; transform: none; }
    .curve .line { stroke-dasharray: var(--len, 2000); stroke-dashoffset: var(--len, 2000); animation: draw 2.4s cubic-bezier(.65,.05,.25,1) .35s forwards; }
    .curve .shade { opacity: 0; animation: fade 1.2s ease 1.8s forwards; }
    .curve .ring { opacity: 0; transform-box: fill-box; transform-origin: center; animation: pop .55s cubic-bezier(.3,1.6,.5,1) 2.55s forwards; }
    @keyframes draw { to { stroke-dashoffset: 0; } }
    @keyframes fade { to { opacity: 1; } }
    @keyframes pop { from { opacity: 0; transform: scale(.3); } to { opacity: 1; transform: scale(1); } }
    @media (prefers-reduced-motion: reduce) {
      html { scroll-behavior: auto; }
      .reveal { opacity: 1; transform: none; transition: none; }
      .curve .line, .curve .shade, .curve .ring { animation: none; stroke-dashoffset: 0; opacity: 1; }
      .cap:hover { transform: none; }
    }
  </style>
</head>
<body>
<div class="ambient" aria-hidden="true">
  <div class="glow a" data-speed="0.25"></div>
  <div class="glow b" data-speed="-0.12"></div>
  <div class="grain"></div>
</div>

<header class="top">
  <div class="bar" id="bar">
    <a class="brand" href="#top" aria-label="Episia, back to top">
      <svg viewBox="0 0 100 100" aria-hidden="true">
        <path d="M70 16H50a34 34 0 0 0 0 68h8" fill="none" stroke="currentColor" stroke-width="7.5" stroke-linecap="round"/>
        <path d="M38 41h28M38 59h20" stroke="currentColor" stroke-width="7.5" stroke-linecap="round"/>
        <circle cx="69" cy="80" r="6" fill="none" stroke="#e8692c" stroke-width="4.5"/>
      </svg>
      <b>EPISIA</b>
    </a>
    <nav aria-label="Main">
      <a class="opt" href="#playground">Playground</a>
      <a class="opt" href="#validation">Validation</a>
      <a href="https://episia.readthedocs.io">Docs</a>
      <a class="gh" href="https://github.com/Xcept-Health/episia">GitHub</a>
      <button class="theme" type="button" id="theme" aria-label="Switch to light theme" title="Switch theme">
        <svg class="moon" viewBox="0 0 24 24" aria-hidden="true"><path d="M20 14.5A8 8 0 0 1 9.5 4a8 8 0 1 0 10.5 10.5z" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linejoin="round"/></svg>
        <svg class="sun" viewBox="0 0 24 24" aria-hidden="true"><circle cx="12" cy="12" r="4.2" fill="none" stroke="currentColor" stroke-width="1.8"/><path d="M12 2.5v2.2M12 19.3v2.2M2.5 12h2.2M19.3 12h2.2M5.3 5.3l1.6 1.6M17.1 17.1l1.6 1.6M5.3 18.7l1.6-1.6M17.1 6.9l1.6-1.6" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"/></svg>
      </button>
      <a class="btn primary small" href="#try">Try it</a>
    </nav>
  </div>
</header>

<main id="top">
  <!-- Hero -->
  <section class="hero">
    <div class="wrap hero-grid">
      <div>
        <a class="status" href="https://github.com/pyOpenSci/software-submission/issues/317">
          <span class="dot" aria-hidden="true"></span>
          <span>Open source, in peer review at pyOpenSci</span>
        </a>
        <h1>Field epidemiology in Python.</h1>
        <p class="sub">From a line list to a report you can send: measures of association, surveillance alerts, epidemic models and DHIS2 data, in one library that keeps working when the connection does not.</p>
        <div class="cta-row">
          <a class="btn primary" href="#try">Try it in your browser</a>
          <a class="btn ghost" href="https://episia.readthedocs.io/en/latest/quickstart.html">Read the quickstart</a>
        </div>
        <div class="install">
          <span id="cmd">pip install episia</span>
          <button type="button" id="copy" aria-live="polite">Copy</button>
        </div>
      </div>

      <div class="stage" id="stage" data-speed="-0.06">
        <div class="stage-head">
          <strong>SEIR, one million people</strong>
          <span>epi.seir(...).run()</span>
        </div>
        <svg class="curve" viewBox="0 0 520 300" role="img" aria-label="Epidemic curve of an SEIR model: infections rise, peak around day 85 and fall">
          <defs>
            <linearGradient id="shade" x1="0" y1="0" x2="0" y2="1">
              <stop offset="0" stop-color="currentColor" stop-opacity=".16"/>
              <stop offset="1" stop-color="currentColor" stop-opacity="0"/>
            </linearGradient>
          </defs>
          <line class="axis" x1="14" y1="262" x2="506" y2="262"/>
          <path class="shade" id="hero-shade" d=""/>
          <path class="line" id="hero-line" d=""/>
          <circle class="ring" id="hero-ring" cx="0" cy="0" r="11"/>
          <text x="14" y="288">day 0</text>
          <text x="506" y="288" text-anchor="end">day 365</text>
        </svg>
        <div class="stage-foot">
          <div class="metric"><b>4.90</b><span>R0</span></div>
          <div class="metric"><b>331,751</b><span>peak, day 85</span></div>
          <div class="metric"><b>99.2%</b><span>infected</span></div>
        </div>
      </div>
    </div>

    <div class="wrap">
      <div class="trust">
        <span><b>1,700+</b> automated tests</span>
        <span>Results checked against <b>statsmodels, SciPy and R</b></span>
        <span>Python <b>3.10 to 3.14</b></span>
        <span><b>MIT</b> licence, citable with a DOI</span>
      </div>
    </div>
  </section>

  <!-- Playground -->
  <section id="playground">
    <div class="wrap">
      <div class="head reveal">
        <h2>See what fewer contacts change.</h2>
        <p>Move the sliders. The SEIR model reruns as you drag, and the code below updates to the same two runs in Episia, which give the same numbers.</p>
      </div>

      <div class="panel play reveal">
        <form class="controls" id="controls" aria-label="Model parameters">
          <div class="field">
            <label for="r0">Basic reproduction number <output id="r0-out" for="r0">2.5</output></label>
            <input type="range" id="r0" min="1.1" max="6" step="0.1" value="2.5">
            <small>Average number of people one case infects in a fully susceptible population.</small>
          </div>
          <div class="field">
            <label for="inc">Incubation period <output id="inc-out" for="inc">5 days</output></label>
            <input type="range" id="inc" min="1" max="14" step="0.5" value="5">
          </div>
          <div class="field">
            <label for="inf">Infectious period <output id="inf-out" for="inf">7 days</output></label>
            <input type="range" id="inf" min="2" max="21" step="0.5" value="7">
          </div>
          <div class="field">
            <label for="cut">Contact reduction <output id="cut-out" for="cut">30%</output></label>
            <input type="range" id="cut" min="0" max="80" step="5" value="30">
            <small>Distancing, school closures or masks lower the transmission rate for the whole epidemic.</small>
          </div>
        </form>

        <div class="chart-wrap">
          <div class="legend" aria-hidden="true">
            <span><i></i>Infectious, fewer contacts</span>
            <span><i class="exp"></i>Exposed</span>
            <span><i class="base"></i>Infectious, no change</span>
          </div>
          <svg id="seir" viewBox="0 0 720 320" role="img" aria-label="Number of infectious people over 365 days, with and without fewer contacts">
            <g class="grid" id="grid"></g>
            <path class="Iarea" id="p-area" d=""/>
            <path class="base" id="p-base" d=""/>
            <path class="E" id="p-e" d=""/>
            <path class="I" id="p-i" d=""/>
          </svg>
          <div class="metrics" aria-live="polite">
            <div class="metric"><b id="m-peak">0</b><span>peak infectious</span></div>
            <div class="metric"><b id="m-day">0</b><span>day of the peak</span></div>
            <div class="metric"><b id="m-size">0%</b><span>ever infected</span></div>
            <div class="metric"><b id="m-avert">0</b><span>infections averted</span></div>
          </div>
          <div class="snippet">
            <pre id="snippet"></pre>
            <button class="btn ghost small" type="button" id="copy-snippet">Copy code</button>
          </div>
          <p class="note">The chart solves the SEIR equations in JavaScript so it can answer while you drag. Paste the code in the next section to run it with Episia itself.</p>
        </div>
      </div>
    </div>
  </section>

  <!-- Real Python in the browser -->
  <section id="try">
    <div class="wrap">
      <div class="head reveal">
        <h2>Run the real library. Nothing to install.</h2>
        <p>Python runs inside this page with Pyodide and installs Episia from PyPI. Edit any example and press Run. The first run downloads Python and its scientific packages, about 30 MB, once.</p>
      </div>

      <div class="panel ide reveal">
        <div class="ide-left">
          <div class="tabs" role="tablist" aria-label="Examples">
            <button class="tab" role="tab" aria-selected="true" data-ex="cohort">Cohort study</button>
            <button class="tab" role="tab" aria-selected="false" data-ex="seir">Epidemic model</button>
            <button class="tab" role="tab" aria-selected="false" data-ex="survey">Survey</button>
            <button class="tab" role="tab" aria-selected="false" data-ex="alerts">Alerts</button>
          </div>
          <label class="sr" for="code">Python code</label>
          <div class="editor">
            <pre id="hl" aria-hidden="true"></pre>
            <textarea id="code" spellcheck="false" autocapitalize="off" autocomplete="off" wrap="off"></textarea>
          </div>
          <div class="run-bar">
            <span class="hint">Ctrl + Enter to run</span>
            <button class="btn primary small" type="button" id="run">Run</button>
          </div>
        </div>
        <div class="ide-right">
          <div class="out-head">
            <strong>Output</strong>
            <span class="pill" id="state">Not started</span>
          </div>
          <div class="progress" aria-hidden="true"><i id="bar-fill"></i></div>
          <pre id="out" aria-live="polite"><span class="s">Press Run to start Python in your browser.</span></pre>
          <div id="fig"></div>
        </div>
      </div>
    </div>
  </section>

  <!-- Capabilities -->
  <section id="features">
    <div class="wrap">
      <div class="head reveal">
        <h2>The daily work of a surveillance unit, in one API.</h2>
        <p>Every function returns a result you can print, plot, export, or drop into a report.</p>
      </div>
      <div class="caps">
        <article class="cap reveal">
          <svg viewBox="0 0 40 40" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" aria-hidden="true"><rect x="6" y="6" width="28" height="28" rx="6"/><path d="M20 6v28M6 20h28"/><circle cx="27" cy="27" r="3" stroke="#e8692c"/></svg>
          <h3>Measures of association</h3>
          <p>Risk and odds ratios with Katz, Woolf, score or exact intervals, Mantel-Haenszel for stratified data, attributable fractions, chi-square and Fisher tests.</p>
        </article>
        <article class="cap reveal">
          <svg viewBox="0 0 40 40" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M5 30h30"/><path d="M8 26l6-6 5 4 7-10 6 6"/><circle cx="26" cy="14" r="3" stroke="#e8692c"/></svg>
          <h3>Surveillance and alerts</h3>
          <p>Weekly counts from CSV or DHIS2, aggregation by week or district, alerts on a threshold, a z-score or the historical endemic channel, reporting completeness.</p>
        </article>
        <article class="cap reveal">
          <svg viewBox="0 0 40 40" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" aria-hidden="true"><path d="M5 32c6 0 8-2 11-10s5-14 8-14 5 8 8 14c2 4 3 6 5 6"/><circle cx="33" cy="28" r="3" stroke="#e8692c"/></svg>
          <h3>Epidemic models</h3>
          <p>SIR, SEIR and SEIRD with one <code>.run()</code>, intervention scenarios, Monte Carlo sensitivity analysis, calibration to weekly cases, R(t) with the Cori method.</p>
        </article>
        <article class="cap reveal">
          <svg viewBox="0 0 40 40" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" aria-hidden="true"><circle cx="18" cy="18" r="11"/><path d="M26 26l8 8"/><circle cx="18" cy="18" r="3" stroke="#e8692c"/></svg>
          <h3>Diagnostic tests</h3>
          <p>Sensitivity, specificity, predictive values at any prevalence, likelihood ratios with intervals, ROC curves with the optimal threshold.</p>
        </article>
        <article class="cap reveal">
          <svg viewBox="0 0 40 40" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" aria-hidden="true"><path d="M10 34V10l6-4h14v28z"/><path d="M15 16h10M15 22h10M15 28h6"/><circle cx="30" cy="30" r="3" stroke="#e8692c"/></svg>
          <h3>Reports that travel</h3>
          <p>One call turns a result into an HTML report that embeds its charts and opens on any computer, offline. Markdown and JSON too.</p>
        </article>
        <article class="cap reveal">
          <svg viewBox="0 0 40 40" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" aria-hidden="true"><rect x="6" y="9" width="28" height="20" rx="3"/><path d="M14 34h12M20 29v5"/><circle cx="20" cy="19" r="3" stroke="#e8692c"/></svg>
          <h3>Study planning</h3>
          <p>Sample sizes for surveys, cohort and case-control studies and diagnostic accuracy, each with the formula it uses.</p>
        </article>
      </div>
    </div>
  </section>

  <!-- Validation -->
  <section id="validation">
    <div class="wrap trust-grid">
      <div class="reveal">
        <h2>Numbers you can defend.</h2>
        <p style="color:var(--muted);margin:0 0 8px">Every statistical result is compared with an established, independent implementation, never with Episia's own output. These comparisons run as tests on every change.</p>
        <div class="facts">
          <div class="fact"><span class="ring" aria-hidden="true"></span><p><b>Open peer review.</b> Episia is being reviewed by <a href="https://github.com/pyOpenSci/software-submission/issues/317">pyOpenSci</a>, in public. Every reviewer finding and its fix is on GitHub.</p></div>
          <div class="fact"><span class="ring" aria-hidden="true"></span><p><b>Rerun it yourself.</b> The <a href="https://github.com/Xcept-Health/episia/blob/main/examples/validation.ipynb">validation notebook</a> shows each comparison side by side.</p></div>
          <div class="fact"><span class="ring" aria-hidden="true"></span><p><b>Cite it.</b> Archived on Zenodo, <a href="https://doi.org/10.5281/zenodo.19429373">DOI 10.5281/zenodo.19429373</a>, with a <a href="https://doi.org/10.64898/2026.04.17.26350337">preprint on medRxiv</a>.</p></div>
        </div>
      </div>
      <ul class="panel checks reveal" aria-label="What is checked, and against what">
        <li><span>2x2 measures, intervals and p-values</span><span>statsmodels</span></li>
        <li><span>Proportion intervals, five methods</span><span>statsmodels</span></li>
        <li><span>Chi-square and Fisher's exact test</span><span>SciPy</span></li>
        <li><span>Exact odds-ratio interval</span><span>R fisher.test</span></li>
        <li><span>Mantel-Haenszel and Breslow-Day</span><span>statsmodels</span></li>
        <li><span>Likelihood-ratio intervals</span><span>statsmodels</span></li>
        <li><span>Logistic regression</span><span>statsmodels</span></li>
        <li><span>SIR final size, SEIR trajectories</span><span>analytic, SciPy</span></li>
        <li><span>R(t), Cori estimator</span><span>renewal process</span></li>
      </ul>
    </div>
  </section>

  <!-- Audience -->
  <section id="who">
    <div class="wrap">
      <div class="head reveal">
        <h2>Built where the connection drops.</h2>
        <p>Episia was born in Ouagadougou, Burkina Faso, where analyses often run on one laptop with an unreliable connection. It is made for that reality, wherever it happens.</p>
      </div>
      <div class="people">
        <div class="person reveal">
          <h3>Surveillance and outbreak teams</h3>
          <p>Epidemiologists in ministries of health, district teams, NGOs and field missions who need answers from this week's data, on site.</p>
        </div>
        <div class="person reveal">
          <h3>Teachers and trainees</h3>
          <p>Field epidemiology training programmes and schools of public health: one free, documented tool instead of a stack of calculators.</p>
        </div>
        <div class="person reveal">
          <h3>Public health data teams</h3>
          <p>Analysts who already work in Python and want epidemiological measures and DHIS2 data inside their pipelines.</p>
        </div>
      </div>
    </div>
  </section>

  <!-- Final call to action -->
  <section style="padding-top:0">
    <div class="wrap">
      <div class="panel final reveal">
        <h2>Start with one line.</h2>
        <p>Install Episia, open the quickstart, and run your first analysis in a few minutes.</p>
        <div class="cta-row">
          <button class="btn primary" type="button" data-copy="pip install episia">Copy pip install episia</button>
          <a class="btn ghost" href="https://episia.readthedocs.io/en/latest/quickstart.html">Read the quickstart</a>
          <a class="btn ghost" href="https://github.com/Xcept-Health/episia">Star on GitHub</a>
        </div>
      </div>
    </div>
  </section>
</main>

<footer>
  <div class="wrap">
    <div>
      <p>Episia is an open-source project by <a href="https://xcept-health.com">Xcept-Health</a>, Ouagadougou, Burkina Faso.</p>
      <p>Latest release <span id="latest">v0.1.4</span>, MIT licence.</p>
    </div>
    <nav aria-label="Footer">
      <a href="https://episia.readthedocs.io">Documentation</a>
      <a href="https://github.com/Xcept-Health/episia/releases">Releases</a>
      <a href="https://github.com/Xcept-Health/episia/issues">Report a problem</a>
      <a href="https://pypi.org/project/episia/">PyPI</a>
    </nav>
  </div>
</footer>

<script>
(() => {
  const reduce = matchMedia("(prefers-reduced-motion: reduce)").matches;
  const $ = (id) => document.getElementById(id);
  const fmt = (n) => Math.round(n).toLocaleString("en-US");

  // ---------- SEIR solver (RK4), shared by the hero and the playground ----------
  function seir({ r0, inc, inf, cut = 0, day = 1e9, N = 1e6, I0 = 10, E0 = 50, days = 365, dt = 0.25 }) {
    const sigma = 1 / inc, gamma = 1 / inf, beta0 = r0 * gamma;
    let S = N - I0 - E0, E = E0, I = I0, R = 0;
    const out = { t: [], E: [], I: [], S: [] };
    const f = (t, S, E, I) => {
      const beta = t >= day ? beta0 * (1 - cut) : beta0;
      const inf_ = beta * S * I / N;
      return [-inf_, inf_ - sigma * E, sigma * E - gamma * I];
    };
    const steps = Math.round(days / dt);
    for (let k = 0; k <= steps; k++) {
      const t = k * dt;
      if (k % 4 === 0) { out.t.push(t); out.S.push(S); out.E.push(E); out.I.push(I); }
      const a = f(t, S, E, I);
      const b = f(t + dt / 2, S + dt / 2 * a[0], E + dt / 2 * a[1], I + dt / 2 * a[2]);
      const c = f(t + dt / 2, S + dt / 2 * b[0], E + dt / 2 * b[1], I + dt / 2 * b[2]);
      const d = f(t + dt, S + dt * c[0], E + dt * c[1], I + dt * c[2]);
      S += dt / 6 * (a[0] + 2 * b[0] + 2 * c[0] + d[0]);
      E += dt / 6 * (a[1] + 2 * b[1] + 2 * c[1] + d[1]);
      I += dt / 6 * (a[2] + 2 * b[2] + 2 * c[2] + d[2]);
      R = N - S - E - I;
    }
    out.N = N; out.everInfected = (N - S) / N;
    return out;
  }
  const pathOf = (xs, ys, X, Y) => xs.map((x, i) => (i ? "L" : "M") + X(x).toFixed(1) + " " + Y(ys[i]).toFixed(1)).join("");

  // ---------- Hero curve: the README quickstart model ----------
  (function hero() {
    const sim = seir({ r0: 4.9, inc: 5.2, inf: 14 });
    const max = Math.max(...sim.I);
    const X = (t) => 14 + t / 365 * 492, Y = (v) => 262 - v / max * 228;
    const d = pathOf(sim.t, sim.I, X, Y);
    const line = $("hero-line");
    line.setAttribute("d", d);
    $("hero-shade").setAttribute("d", d + `L${X(365)} 262L${X(0)} 262Z`);
    const k = sim.I.indexOf(max);
    $("hero-ring").setAttribute("cx", X(sim.t[k])); $("hero-ring").setAttribute("cy", Y(max));
    line.style.setProperty("--len", Math.ceil(line.getTotalLength()));
  })();

  // ---------- Playground ----------
  const ids = ["r0", "inc", "inf", "cut"];
  const W = 720, H = 320, L = 52, Rr = 12, T = 14, B = 34;
  const grid = $("grid");
  function render() {
    const v = Object.fromEntries(ids.map((id) => [id, parseFloat($(id).value)]));
    ids.forEach((id) => { const el = $(id); el.style.setProperty("--p", ((el.value - el.min) / (el.max - el.min) * 100) + "%"); });
    $("r0-out").textContent = v.r0.toFixed(1);
    $("inc-out").textContent = v.inc + " days";
    $("inf-out").textContent = v.inf + " days";
    $("cut-out").textContent = v.cut + "%";

    const base = seir({ r0: v.r0, inc: v.inc, inf: v.inf });
    const run = seir({ r0: v.r0, inc: v.inc, inf: v.inf, cut: v.cut / 100, day: 0 });
    const max = Math.max(...base.I, ...run.I, 1);
    const X = (t) => L + t / 365 * (W - L - Rr), Y = (y) => H - B - y / max * (H - T - B);

    // grid and axis labels
    let g = "";
    for (let i = 0; i <= 4; i++) {
      const y = Y(max * i / 4);
      g += `<line x1="${L}" x2="${W - Rr}" y1="${y}" y2="${y}"/><text x="${L - 10}" y="${y + 4}" text-anchor="end">${i ? Math.round(max * i / 4 / 1000) + "k" : "0"}</text>`;
    }
    for (const t of [0, 90, 180, 270, 365]) g += `<text x="${X(t)}" y="${H - 10}" text-anchor="middle">day ${t}</text>`;
    grid.innerHTML = g;

    const dI = pathOf(run.t, run.I, X, Y);
    $("p-i").setAttribute("d", dI);
    $("p-area").setAttribute("d", dI + `L${X(365)} ${Y(0)}L${X(0)} ${Y(0)}Z`);
    $("p-e").setAttribute("d", pathOf(run.t, run.E, X, Y));
    $("p-base").setAttribute("d", pathOf(base.t, base.I, X, Y));
    $("p-base").style.display = v.cut > 0 ? "" : "none";

    const peak = Math.max(...run.I);
    $("m-peak").textContent = fmt(peak);
    $("m-day").textContent = fmt(run.t[run.I.indexOf(peak)]);
    $("m-size").textContent = (run.everInfected * 100).toFixed(1) + "%";
    $("m-avert").textContent = fmt(Math.max(0, (base.everInfected - run.everInfected) * run.N));

    const r = (x) => +x.toFixed(5);
    const beta = v.r0 / v.inf;
    $("snippet").textContent =
`from episia import epi

def run(beta):
    return epi.seir(N=1_000_000, I0=10, E0=50, beta=beta,
                    sigma=1/${v.inc}, gamma=1/${v.inf}).run()

before = run(${r(beta)})
after = run(${r(beta)} * (1 - ${v.cut / 100}))   # ${v.cut}% fewer contacts
print(after)
print(f"Infections averted: {(before.final_size - after.final_size) * 1_000_000:,.0f}")`;
  }
  let raf = 0;
  ids.forEach((id) => $(id).addEventListener("input", () => { cancelAnimationFrame(raf); raf = requestAnimationFrame(render); }));
  render();

  // ---------- Copy buttons ----------
  async function copyText(text, btn, label) {
    try { await navigator.clipboard.writeText(text); btn.textContent = "Copied"; }
    catch (e) { btn.textContent = "Press Ctrl + C"; }
    setTimeout(() => { btn.textContent = label; }, 1600);
  }
  $("copy").addEventListener("click", (e) => copyText($("cmd").textContent, e.currentTarget, "Copy"));
  $("copy-snippet").addEventListener("click", (e) => copyText($("snippet").textContent, e.currentTarget, "Copy code"));
  document.querySelectorAll("[data-copy]").forEach((b) => {
    const label = b.textContent;
    b.addEventListener("click", () => copyText(b.dataset.copy, b, label));
  });

  // ---------- Examples ----------
  const EXAMPLES = {
    cohort:
`from episia import epi

# A vaccine cohort: 12 cases among 3,000 vaccinated,
# 87 cases among 3,000 unvaccinated.
# Episia's 2x2 layout:
#   a = exposed cases       b = unexposed cases
#   c = exposed non-cases   d = unexposed non-cases
rr = epi.risk_ratio(a=12, b=87, c=2988, d=2913)
print(rr)
print(f"p-value: {rr.p_value:.2e}")
ve, lo, hi = 1 - rr.estimate, 1 - rr.ci_upper, 1 - rr.ci_lower
print(f"Vaccine efficacy: {ve:.1%} (95% CI {lo:.1%} to {hi:.1%})")

# Exact interval, as in Fisher's test
orr = epi.odds_ratio(a=12, b=87, c=2988, d=2913, method="exact")
print(orr)`,
    seir:
`from episia import epi

model = epi.seir(N=1_000_000, I0=10, E0=50,
                 beta=0.35, sigma=1/5.2, gamma=1/14)
result = model.run()
print(result)

show(result.plot())   # interactive chart below`,
    survey:
`from episia import epi

# 45 positive tests among 200 people surveyed
for method in ["wilson", "exact", "agresti_coull"]:
    p = epi.proportion_ci(k=45, n=200, method=method)
    print(f"{method:14s} {p}")

# Diagnostic accuracy of a rapid test
dx = epi.diagnostic(tp=80, fp=10, fn=20, tn=90)
print(f"\\nSensitivity {dx.sensitivity:.1%}, specificity {dx.specificity:.1%}")
print(f"LR+ {dx.lr_positive:.1f}, LR- {dx.lr_negative:.2f}")`,
    alerts:
`import numpy as np
import pandas as pd
from episia.data.surveillance import AlertEngine, SurveillanceDataset

# Four years of daily cases, with an outbreak in March 2023
rng = np.random.default_rng(1)
dates = pd.date_range("2020-01-01", "2023-12-31", freq="D")
cases = rng.poisson(5, len(dates))
outbreak = (dates >= "2023-03-01") & (dates < "2023-04-15")
cases[outbreak] += rng.poisson(9, outbreak.sum())

ds = SurveillanceDataset(pd.DataFrame({"date": dates, "cases": cases}))
alerts = AlertEngine(ds).run(use_endemic_channel=True,
                             historical_years=[2020, 2021, 2022],
                             zscore_threshold=99)
recent = [a for a in alerts if pd.Timestamp(a.period).year == 2023]
print(f"{len(recent)} weeks of 2023 above the historical P75")
print("Highest, relative to the usual level:")
for a in sorted(recent, key=lambda a: a.value / a.threshold, reverse=True)[:5]:
    print(" ", a.message)`,
  };
  const code = $("code"), hl = $("hl");
  const tabs = document.querySelectorAll(".tab");
  const KW = /^(?:from|import|as|def|return|for|in|if|elif|else|while|with|lambda|and|or|not|is|None|True|False|print|await|async|try|except|class|pass|break|continue)$/;
  const esc = (s) => s.replace(/&/g, "&amp;").replace(/</g, "&lt;");
  function highlight(src) {
    const re = /(#[^\n]*)|((?:[rfbRFB]{1,2})?(?:"(?:\\.|[^"\\\n])*"|'(?:\\.|[^'\\\n])*'))|(\b\d[\d_]*(?:\.\d+)?(?:e[-+]?\d+)?\b)|([A-Za-z_]\w*)(?=\s*\()|([A-Za-z_]\w*)/g;
    let out = "", last = 0, m;
    while ((m = re.exec(src))) {
      out += esc(src.slice(last, m.index)); last = re.lastIndex;
      const s = esc(m[0]);
      if (m[1]) out += `<span class="tok-c">${s}</span>`;
      else if (m[2]) out += `<span class="tok-s">${s}</span>`;
      else if (m[3]) out += `<span class="tok-n">${s}</span>`;
      else if (KW.test(m[0])) out += `<span class="tok-k">${s}</span>`;
      else if (m[4]) out += `<span class="tok-f">${s}</span>`;
      else out += s;
    }
    return out + esc(src.slice(last)) + "\n";
  }
  const paint = () => { hl.innerHTML = highlight(code.value); hl.scrollTop = code.scrollTop; hl.scrollLeft = code.scrollLeft; };
  code.addEventListener("input", paint);
  code.addEventListener("scroll", () => { hl.scrollTop = code.scrollTop; hl.scrollLeft = code.scrollLeft; });
  function selectExample(name) {
    tabs.forEach((t) => t.setAttribute("aria-selected", t.dataset.ex === name));
    code.value = EXAMPLES[name]; code.scrollTop = 0; code.scrollLeft = 0; paint();
  }
  tabs.forEach((t) => t.addEventListener("click", () => selectExample(t.dataset.ex)));
  selectExample("cohort");

  // ---------- Python in the browser (Pyodide) ----------
  const out = $("out"), state = $("state"), fill = $("bar-fill"), runBtn = $("run"), fig = $("fig");
  const PYODIDE = "https://cdn.jsdelivr.net/pyodide/v0.27.5/full/";
  const PLOTLY = "https://cdn.plot.ly/plotly-2.35.2.min.js";
  let py = null, ready = false, booting = null;
  const setState = (text, cls, pct) => {
    state.textContent = text; state.className = "pill " + (cls || "");
    if (pct !== undefined) fill.style.width = pct + "%";
  };
  const line = (text, cls) => {
    const s = document.createElement("span"); if (cls) s.className = cls;
    s.textContent = text + "\n"; out.appendChild(s);
  };
  const loadScript = (src) => new Promise((ok, ko) => {
    const s = document.createElement("script"); s.src = src; s.onload = ok;
    s.onerror = () => ko(new Error("Could not download " + src)); document.head.appendChild(s);
  });
  window.episiaShow = async (json) => {
    if (!window.Plotly) await loadScript(PLOTLY);
    const f = JSON.parse(json);
    f.layout = Object.assign({}, f.layout, { paper_bgcolor: "rgba(0,0,0,0)", plot_bgcolor: "rgba(0,0,0,0)", font: { color: getComputedStyle(document.documentElement).getPropertyValue("--muted").trim(), family: "Outfit, sans-serif" }, margin: { l: 50, r: 16, t: 40, b: 40 } });
    const div = document.createElement("div"); div.style.height = "360px"; fig.appendChild(div);
    window.Plotly.newPlot(div, f.data, f.layout, { responsive: true, displaylogo: false });
  };
  async function boot() {
    out.textContent = "";
    const t0 = performance.now();
    setState("Downloading Python", "busy", 10);
    line("Starting Python in your browser...", "s");
    if (!window.loadPyodide) await loadScript(PYODIDE + "pyodide.js");
    py = py || await loadPyodide({ indexURL: PYODIDE });
    setState("Loading the scientific stack", "busy", 35);
    line("Loading NumPy, SciPy, pandas, Matplotlib, scikit-learn and statsmodels...", "s");
    await py.loadPackage(["micropip", "numpy", "scipy", "pandas", "matplotlib", "scikit-learn", "statsmodels"]);
    setState("Installing Episia", "busy", 75);
    line("Installing Plotly and Episia from PyPI...", "s");
    await py.runPythonAsync(`
import micropip
await micropip.install(["plotly", "episia"])
import matplotlib
matplotlib.use("Agg")
import js, episia
def show(fig):
    """Draw a Plotly figure below the output."""
    js.episiaShow(fig.to_json())
print(f"Episia {episia.__version__} ready")
`);
    ready = true;
    setState("Ready", "ok", 100);
    line(`Ready in ${((performance.now() - t0) / 1000).toFixed(0)} s. Next runs are instant.`, "s");
    line("");
  }
  async function run() {
    runBtn.disabled = true;
    try {
      if (!ready) { booting = booting || boot(); await booting; }
      fig.innerHTML = "";
      setState("Running", "busy");
      line(">>> run", "s");
      py.setStdout({ batched: (s) => line(s) });
      py.setStderr({ batched: (s) => line(s, "e") });
      await py.runPythonAsync(code.value);
      setState("Done", "ok", 100);
    } catch (err) {
      const msg = String(err && err.message || err);
      const last = msg.trim().split("\n").slice(-1)[0];
      if (!ready) {
        booting = null;
        line("Episia could not be installed in the browser: " + last, "e");
        line("Press Run to try again, or install it on your computer with: pip install episia", "s");
        setState("Could not start", "err", 0);
      } else {
        line(last, "e");
        setState("Error in your code", "err");
      }
    } finally {
      runBtn.disabled = false;
      out.scrollTop = out.scrollHeight;
    }
  }
  runBtn.addEventListener("click", run);
  code.addEventListener("keydown", (e) => {
    if ((e.ctrlKey || e.metaKey) && e.key === "Enter") { e.preventDefault(); run(); }
    if (e.key === "Tab" && !e.shiftKey) {
      e.preventDefault();
      const s = code.selectionStart;
      code.setRangeText("    ", s, code.selectionEnd, "end"); paint();
    }
  });

  // ---------- Theme ----------
  const themeBtn = $("theme"), root = document.documentElement;
  function applyTheme(name, save) {
    root.dataset.theme = name;
    themeBtn.setAttribute("aria-label", name === "dark" ? "Switch to light theme" : "Switch to dark theme");
    $("theme-color").setAttribute("content", name === "dark" ? "#000000" : "#f6f5f3");
    if (save) { try { localStorage.setItem("episia-theme", name); } catch (e) {} }
  }
  applyTheme(root.dataset.theme || "dark", false);
  themeBtn.addEventListener("click", () => applyTheme(root.dataset.theme === "dark" ? "light" : "dark", true));

  // ---------- Header, reveal, parallax ----------
  const bar = $("bar");
  const layers = [...document.querySelectorAll("[data-speed]")];
  let ticking = false;
  function onScroll() {
    bar.classList.toggle("scrolled", scrollY > 24);
    if (!reduce) layers.forEach((el) => { el.style.transform = `translate3d(0, ${scrollY * parseFloat(el.dataset.speed)}px, 0)`; });
    ticking = false;
  }
  addEventListener("scroll", () => { if (!ticking) { ticking = true; requestAnimationFrame(onScroll); } }, { passive: true });
  onScroll();

  if (!reduce && "IntersectionObserver" in window) {
    const io = new IntersectionObserver((entries) => entries.forEach((e) => {
      if (e.isIntersecting) { e.target.classList.add("in"); io.unobserve(e.target); }
    }), { rootMargin: "0px 0px -8% 0px" });
    document.querySelectorAll(".reveal").forEach((el, i) => { el.style.transitionDelay = (i % 3) * 70 + "ms"; io.observe(el); });
  } else {
    document.querySelectorAll(".reveal").forEach((el) => el.classList.add("in"));
  }

  // ---------- Latest release, read from GitHub (static fallback stays) ----------
  fetch("https://api.github.com/repos/Xcept-Health/episia/releases/latest", { headers: { Accept: "application/vnd.github+json" } })
    .then((r) => (r.ok ? r.json() : null))
    .then((r) => { if (r && r.tag_name) $("latest").textContent = r.tag_name; })
    .catch(() => {});
})();
</script>
</body>
</html>
'@
if (Test-Path $p) { $bad++; "EXISTE DEJA : docs/index.html" } else { [IO.File]::WriteAllText($p, $b.Replace("`r`n", "`n") + "`n", $utf8); $ok++ }
"$ok remplacement(s) OK, $bad non trouve(s)"