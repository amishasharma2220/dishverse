export default function HomePage() {
  return (
    <main id="main" className="mx-auto flex min-h-dvh max-w-2xl flex-col justify-center gap-6 px-6 py-16">
      <p className="text-sm font-medium uppercase tracking-wide text-muted">Development build</p>
      <h1 className="text-4xl font-semibold text-text">Dishverse</h1>
      <p className="text-lg text-muted">A world of flavours. A universe of recipes.</p>
      <p className="rounded-dv border border-border bg-surface p-4 text-sm text-muted">
        The biryani vertical slice is being built. No recipe content is published yet.
      </p>
    </main>
  );
}
