import js from "@eslint/js";

export default [
  js.config({
    files: ["**/*.js"],
    rules: {
      complexity: ["error", { max: 10 }],
      // ...add other rules as needed
    },
  }),
];
