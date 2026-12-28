// Runs in the page itself, because content scripts can't see React's data.
// Copies the areas Whereby laid its windows out in to an attribute that content.js reads.
// If this can't run, content.js estimates the areas from the window positions.
setInterval(() => {
  for (const stage of document.querySelectorAll('[class*="_VideoStageLayout_"][data-wb-want]')) {
    let out = [];
    try {
      const key = Object.keys(stage).find(k => k.startsWith('__reactFiber$'));
      let fiber = key && stage[key];
      while (fiber && !fiber.memoizedProps?.layoutVideoStage) fiber = fiber.return;
      const pack = g => ({
        area: { left: g.origin.left, top: g.origin.top, width: g.bounds.width, height: g.bounds.height },
        first: g.cells[0] && {
          left: g.origin.left + g.paddings.left + g.cells[0].origin.left,
          top: g.origin.top + g.paddings.top + g.cells[0].origin.top,
          width: g.cells[0].bounds.width,
        },
      });
      out = [fiber, fiber?.alternate]
        .map(f => f?.memoizedProps?.layoutVideoStage)
        .filter(Boolean)
        .map(l => ({ main: pack(l.videoGrid), big: pack(l.presentationGrid), gap: l.gridGap }));
    } catch { /* Whereby changed its internals: use the estimate */ }
    const text = JSON.stringify(out);
    if (stage.dataset.wbAreas !== text) stage.dataset.wbAreas = text;
  }
}, 200);
