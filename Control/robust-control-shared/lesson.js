window.addEventListener("DOMContentLoaded", function () {
  if (window.renderMathInElement) {
    renderMathInElement(document.body, {
      delimiters: [
        { left: "\\(", right: "\\)", display: false },
        { left: "\\[", right: "\\]", display: true }
      ],
      throwOnError: false
    });
  }
});

window.L = (function () {
  function fmt(x, n) {
    if (n === undefined) n = 3;
    if (!isFinite(x)) return x > 0 ? "∞" : "-∞";
    if (Math.abs(x) < 1e-12) return "0";
    return Number(x).toFixed(n).replace(/\.?0+$/, "");
  }
  function clamp(x, a, b) { return Math.max(a, Math.min(b, x)); }
  function logspace(a, b, n) {
    var out = [];
    for (var i = 0; i < n; i++) {
      out.push(a * Math.pow(b / a, i / (n - 1)));
    }
    return out;
  }
  function cabs(z) { return Math.hypot(z.re, z.im); }
  function cadd(a, b) { return { re: a.re + b.re, im: a.im + b.im }; }
  function csub(a, b) { return { re: a.re - b.re, im: a.im - b.im }; }
  function cmul(a, b) { return { re: a.re * b.re - a.im * b.im, im: a.re * b.im + a.im * b.re }; }
  function cdiv(a, b) {
    var d = b.re * b.re + b.im * b.im;
    return { re: (a.re * b.re + a.im * b.im) / d, im: (a.im * b.re - a.re * b.im) / d };
  }
  function cscale(a, k) { return { re: a.re * k, im: a.im * k }; }
  function poly(pts) {
    return pts.map(function (p, i) {
      return (i ? "L" : "M") + p[0].toFixed(1) + " " + p[1].toFixed(1);
    }).join(" ");
  }
  function q(name) {
    try { return new URLSearchParams(location.search).get(name); } catch (e) { return null; }
  }
  function el(id) { return document.getElementById(id); }
  return {
    fmt: fmt, clamp: clamp, logspace: logspace, cabs: cabs, cadd: cadd, csub: csub,
    cmul: cmul, cdiv: cdiv, cscale: cscale, poly: poly, q: q, el: el
  };
})();
