module.exports = {
  extends: ['@commitlint/config-conventional'],
  rules: {
    // Dependabot commit bodies contain long URLs and release-note tables.
    'body-max-line-length': [0],
    'footer-max-line-length': [0],
  },
};
