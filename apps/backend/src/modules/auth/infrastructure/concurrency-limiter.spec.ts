import { ConcurrencyLimiter } from './concurrency-limiter';

function deferred(): { promise: Promise<void>; resolve: () => void } {
  let resolve!: () => void;
  const promise = new Promise<void>((done) => (resolve = done));
  return { promise, resolve };
}

describe('ConcurrencyLimiter', () => {
  it('runs at most the allowed number at once, queues the next ones and refuses past the queue', async () => {
    const limiter = new ConcurrencyLimiter(1, 1);
    const first = deferred();
    let running = 0;
    let mostRunning = 0;
    const task = (gate: Promise<void>) => async (): Promise<string> => {
      running++;
      mostRunning = Math.max(mostRunning, running);
      await gate;
      running--;
      return 'done';
    };

    const a = limiter.runIfRoom(task(first.promise));
    const b = limiter.runIfRoom(task(Promise.resolve()));
    const refused = await limiter.runIfRoom(task(Promise.resolve()));
    first.resolve();

    expect(refused).toBeNull();
    expect(await a).toBe('done');
    expect(await b).toBe('done');
    expect(mostRunning).toBe(1);
  });

  it('frees the slot when a task fails', async () => {
    const limiter = new ConcurrencyLimiter(1, 0);
    await expect(limiter.runIfRoom(() => Promise.reject(new Error('boom')))).rejects.toThrow('boom');
    expect(await limiter.runIfRoom(() => Promise.resolve(1))).toBe(1);
  });
});
