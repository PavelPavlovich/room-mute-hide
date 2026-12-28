// Local, declarative visual masks. No page code is executed and no frames leave the tab.
(() => {
  const canvas = document.createElement('canvas');
  canvas.width = 30; canvas.height = 18;
  const ctx = canvas.getContext('2d', { willReadFrequently: true });
  const ZONES = 6, BINS = 9;
  function hsv(r,g,b) {
    r/=255; g/=255; b/=255;
    const max=Math.max(r,g,b), min=Math.min(r,g,b), d=max-min;
    let h=0;
    if(d) h=max===r?60*(((g-b)/d)%6):max===g?60*((b-r)/d+2):60*((r-g)/d+4);
    if(h<0)h+=360;
    return {h,s:max===0?0:d/max,v:max*100};
  }
  function capture(video) {
    if(!video || video.readyState<2 || !video.videoWidth) return null;
    try {
      ctx.drawImage(video,0,0,canvas.width,canvas.height);
      const data=ctx.getImageData(0,0,canvas.width,canvas.height).data;
      const out=Array(ZONES*BINS).fill(0);
      for(let y=0;y<18;y++) for(let x=0;x<30;x++) {
        const i=(y*30+x)*4, c=hsv(data[i],data[i+1],data[i+2]);
        const zone=(y<9?0:3)+(x<10?0:x<20?1:2);
        const bin=c.s<16?8:Math.min(7,Math.floor(c.h/45));
        out[zone*BINS+bin]++;
      }
      for(let z=0;z<ZONES;z++) {
        const start=z*BINS, total=out.slice(start,start+BINS).reduce((a,b)=>a+b,0)||1;
        for(let b=0;b<BINS;b++) out[start+b]/=total;
      }
      return out;
    } catch { return null; }
  }
  function similarity(a,b) {
    if(!Array.isArray(a)||!Array.isArray(b)||a.length!==ZONES*BINS||b.length!==a.length)return 0;
    let sum=0;
    for(let i=0;i<a.length;i++) sum+=Math.min(a[i],b[i]);
    return sum/ZONES;
  }
  globalThis.WB_MASK_ENGINE={capture,similarity};
})();
