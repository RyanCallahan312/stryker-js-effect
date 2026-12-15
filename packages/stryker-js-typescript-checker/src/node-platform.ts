import * as Context from 'effect/Context'

export const NodeExecutable = Context.Reference<string>(
  '@systemfsoftware/stryker-js-typescript-checker/NodeExecutable',
  { defaultValue: () => globalThis.process.execPath },
)
