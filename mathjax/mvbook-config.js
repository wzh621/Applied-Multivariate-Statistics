/* MathJax 3.2.2: preserve Pandoc MathML and render with local TeX/AMS fonts. */
(function () {
  'use strict';
  var assetRoot = new URL('mathjax/', document.baseURI).href.replace(/\/$/, '');
  window.MathJax = {
    loader: {
      paths: {mathjax: assetRoot},
      load: ['[tex]/boldsymbol']
    },
    tex: {
      packages: {'[+]': ['boldsymbol']},
      macros: {
        bm: ['\\boldsymbol{#1}', 1],
        mathbfit: ['\\boldsymbol{\\mathit{#1}}', 1]
      }
    },
    chtml: {
      fontURL: assetRoot + '/output/chtml/fonts/woff-v2',
      matchFontHeight: false,
      scale: 1
    },
    options: {
      enableMenu: false,
      skipHtmlTags: ['script', 'noscript', 'style', 'textarea', 'pre', 'code']
    },
    startup: {
      ready: function () {
        MathJax.startup.defaultReady();
        var font = MathJax.startup.output.font;
        var addFontURLs = font.addFontURLs;
        var embedded = window.MVBookMathFonts;
        if (typeof addFontURLs !== 'function' || !embedded) {
          throw new Error('MVBook MathJax font assets are incomplete');
        }
        /* Use data URLs before MathJax inserts its font stylesheet. This avoids
           file:// WOFF cross-origin restrictions without browser configuration. */
        font.addFontURLs = function (styles, fonts, url) {
          addFontURLs.call(this, styles, fonts, url);
          Object.keys(styles).forEach(function (selector) {
            if (selector.indexOf('@font-face') !== 0) return;
            var face = styles[selector];
            var match = face.src && face.src.match(/(MathJax_[A-Za-z0-9_-]+\.woff)/);
            if (match && embedded[match[1]]) {
              face.src = 'url("' + embedded[match[1]] + '") format("woff")';
            }
          });
        };
      },
      pageReady: function () {
        return MathJax.startup.defaultPageReady().then(function () {
          document.documentElement.dataset.mvbookMath = 'ready';
        });
      }
    }
  };
}());
