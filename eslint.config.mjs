import tseslint from 'typescript-eslint'

export default [
  {
    files: ['composables/**/*.{ts,js}', 'middleware/**/*.{ts,js}', 'plugins/**/*.{ts,js}'],
    languageOptions: {
      parser: tseslint.parser,
    },
    rules: {
      'no-restricted-syntax': [
        'error',
        {
          selector:
            ':statement:has(AwaitExpression) ~ :statement CallExpression[callee.name=/^use.*Store$/][arguments.length=0]:not(CallExpression[callee.property.name="runWithContext"] *)',
          message:
            'await の後に引数なしで useStore() を呼び出すと、SSR時にグローバルの activePinia へフォールバックして状態汚染を引き起こす危険があります。await の前で取得するか、runWithContext または useStore(pinia) を使用してください。',
        },
      ],
    },
  },
]
