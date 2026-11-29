/**
 * Runs at most `maxRunning` tasks at once and keeps at most `maxWaiting` in line. A task that
 * finds the line full is refused at once (`isFull` → the caller throws), instead of waiting.
 */
export class ConcurrencyLimiter {
  private running = 0;
  private readonly waiting: (() => void)[] = [];

  constructor(
    private readonly maxRunning: number,
    private readonly maxWaiting: number,
  ) {}

  /** Returns null, without running the task, when the line is full. */
  async runIfRoom<T>(task: () => Promise<T>): Promise<T | null> {
    if (this.running >= this.maxRunning) {
      if (this.waiting.length >= this.maxWaiting) return null;
      await new Promise<void>((resolve) => this.waiting.push(resolve));
    } else {
      this.running++;
    }
    try {
      return await task();
    } finally {
      const next = this.waiting.shift();
      if (next)
        next(); // hands its slot to the next task: `running` stays the same
      else this.running--;
    }
  }
}
