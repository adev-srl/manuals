# ADEV OxyTrend - animation generator
# Usage:  gifgen.ps1 <scene.txt> <out.gif>
# One scene file per animation; see scenes\*.txt for the format.

param(
  [Parameter(Mandatory=$true)][string]$Scene,
  [Parameter(Mandatory=$true)][string]$Out,
  [switch]$Still,
  [int]$Frame = 0,
  [int]$Colours = 256
)

$code = @'
using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Text;
using System.Globalization;
using System.IO;
using System.Text;

public static class OxyGif
{
    const int W = 640, H = 560;
    static Color C(int rgb) { return Color.FromArgb(255, (rgb >> 16) & 255, (rgb >> 8) & 255, rgb & 255); }
    static readonly Color BG        = C(0xFFFFFF);
    static readonly Color INK       = C(0x1A1A1D);
    static readonly Color MUTED     = C(0x6C686C);
    static readonly Color ACCENT    = C(0xC8102E);
    static readonly Color LINE      = C(0xDCD9D5);
    static readonly Color ALU       = C(0xC7C7C4);
    static readonly Color ALU_EDGE  = C(0x8D8E8B);
    static readonly Color PLATE_INK = C(0x3A3B3E);
    static readonly Color BEZEL     = C(0x2A2C30);
    static readonly Color LCD_BG    = C(0xBED7EF);
    static readonly Color LCD_INK   = C(0x1B1483);
    static readonly Color LCD_BAR   = C(0x1B146C);
    static readonly Color LCD_BARINK= C(0xEEF3FB);
    static readonly Color LCD_TRACK = C(0x9EB7DB);
    static readonly Color KEY       = C(0x2E3034);
    static readonly Color KEY_INK   = C(0xC9C7C3);

    const int CX = 320, CY = 250, R = 190;
    const int LX = 203, LY = 165, LW = 234, LH = 139;

    class F {
        public string Kind = "list";
        public int Key = -1;              // 0 left, 1 up, 2 right, 3 down
        public string Cap = "";
        public int Step = 1, Delay = 60;
        public string Title = "", TitleR = null;
        public string[] Rows = new string[0];
        public int Cur = -1, Edit = -1, Star = -1;
        public string Arrows = "";
        public string Val = "", Unit = "", Hint = "", SoftL = null, SoftR = null, Msg = null;
        public int Ticks = 0;
        public string RangeTxt = "";
        public double Pct = 0;
        public string Temp = "+21.4\u00B0C";   // escaped: PowerShell 5.1 reads this file as ANSI
    }

    static string HeaderTitle = "ADEV OxyTrend";
    static bool Bare = false;
    public static int PalN = 256;

    // ---------------- scene parsing ----------------
    static List<F> Parse(string path)
    {
        var L = new List<F>();
        string lastCap = null;
        int step = 0;
        foreach (var rawLine in File.ReadAllLines(path, new UTF8Encoding(false)))
        {
            string line = rawLine.Trim();
            if (line.Length == 0 || line.StartsWith("#")) continue;
            if (line.StartsWith("TITLE=")) { HeaderTitle = line.Substring(6).Trim(); continue; }

            var parts = line.Split('|');
            var f = new F();
            f.Kind = parts[0].Trim();
            for (int i = 1; i < parts.Length; i++)
            {
                string p = parts[i].Trim();
                int eq = p.IndexOf('=');
                if (eq < 0) continue;
                string k = p.Substring(0, eq).Trim();
                string v = p.Substring(eq + 1).Trim();
                switch (k)
                {
                    case "key":    f.Key = KeyNum(v); break;
                    case "cap":    f.Cap = v; break;
                    case "d":      f.Delay = int.Parse(v, CultureInfo.InvariantCulture); break;
                    case "title":  f.Title = v; break;
                    case "tr":     f.TitleR = v; break;
                    case "rows":   f.Rows = v.Split(';'); break;
                    case "cur":    f.Cur = int.Parse(v, CultureInfo.InvariantCulture); break;
                    case "edit":   f.Edit = int.Parse(v, CultureInfo.InvariantCulture); break;
                    case "star":   f.Star = int.Parse(v, CultureInfo.InvariantCulture); break;
                    case "arrows": f.Arrows = v; break;
                    case "val":    f.Val = v; break;
                    case "unit":   f.Unit = v; break;
                    case "hint":   f.Hint = v; break;
                    case "sl":     f.SoftL = v; break;
                    case "sr":     f.SoftR = v; break;
                    case "msg":    f.Msg = v; break;
                    case "ticks":  f.Ticks = int.Parse(v, CultureInfo.InvariantCulture); break;
                    case "range":  f.RangeTxt = v; break;
                    case "pct":    f.Pct = double.Parse(v, CultureInfo.InvariantCulture); break;
                    case "temp":   f.Temp = v; break;
                }
            }
            if (f.Cap != lastCap) { step++; lastCap = f.Cap; }
            f.Step = step;
            L.Add(f);
        }
        return L;
    }

    static int KeyNum(string v)
    {
        switch (v.ToUpperInvariant()) {
            case "LEFT": return 0; case "UP": return 1;
            case "RIGHT": return 2; case "DOWN": return 3;
            default: return -1;
        }
    }

    // ---------------- drawing ----------------
    static void DrawFrame(Graphics g, F f, int totalSteps)
    {
        g.SmoothingMode = SmoothingMode.AntiAlias;
        g.TextRenderingHint = TextRenderingHint.AntiAliasGridFit;
        g.Clear(BG);

        using (var fTitle = new Font("Segoe UI Semibold", 11.5f))
        using (var bInk = new SolidBrush(INK))
        using (var bMuted = new SolidBrush(MUTED))
        using (var bAcc = new SolidBrush(ACCENT))
        {
            if (!Bare) {
            g.DrawString(HeaderTitle, fTitle, bInk, 26, 16);
            g.FillRectangle(bAcc, 26, 42, 588, 2);
            }

            using (var bAlu = new SolidBrush(ALU))
            using (var pEdge = new Pen(ALU_EDGE, 1.5f))
            {
                g.FillEllipse(bAlu, CX - R, CY - R, R * 2, R * 2);
                using (var pIn = new Pen(C(0xB4B5B2), 1f))
                    g.DrawEllipse(pIn, CX - R + 11, CY - R + 11, (R - 11) * 2, (R - 11) * 2);
                g.DrawEllipse(pEdge, CX - R, CY - R, R * 2, R * 2);
            }
            using (var fNm = new Font("Segoe UI", 14f, FontStyle.Bold | FontStyle.Italic))
            using (var fMd = new Font("Segoe UI", 8.5f))
            using (var bP = new SolidBrush(PLATE_INK))
            using (var sfC = new StringFormat { Alignment = StringAlignment.Center })
            {
                g.DrawString("ADEV", fNm, bP, CX, CY - R + 55, sfC);
                g.DrawString("OxyTrend", fMd, bP, CX, CY - R + 78, sfC);
            }

            using (var bBez = new SolidBrush(BEZEL))
                g.FillRectangle(bBez, LX - 5, LY - 5, LW + 10, LH + 10);
            using (var bL = new SolidBrush(LCD_BG))
                g.FillRectangle(bL, LX, LY, LW, LH);

            if (f.Kind == "measure") DrawMeasure(g, f);
            else if (f.Kind == "bigval") DrawBigVal(g, f);
            else if (f.Kind == "msg") DrawMsg(g, f);
            else DrawList(g, f);

            DrawKeys(g, f.Key);

            if (!Bare)
            using (var fCap = new Font("Segoe UI", 10.5f))
            {
                var lines = Wrap(g, f.Cap, fCap, 580);
                float y = 460;
                foreach (var ln in lines) { g.DrawString(ln, fCap, bInk, 28, y); y += 21; }
            }

            if (!Bare)
            using (var fSm = new Font("Segoe UI", 8.5f))
            using (var sfR = new StringFormat { Alignment = StringAlignment.Far })
            using (var bLine = new SolidBrush(LINE))
            {
                g.FillRectangle(bLine, 28, 528, 500, 3);
                g.FillRectangle(bAcc, 28, 528, (int)(500.0 * f.Step / totalSteps), 3);
                g.DrawString(f.Step.ToString("00") + " / " + totalSteps, fSm, bMuted, 612, 522, sfR);
            }
        }
    }

    static List<string> Wrap(Graphics g, string text, Font f, int maxW)
    {
        var outp = new List<string>();
        if (text == null || text.Length == 0) return outp;
        var words = text.Split(' ');
        string cur = "";
        foreach (var w in words) {
            string t = (cur.Length == 0) ? w : cur + " " + w;
            if (g.MeasureString(t, f).Width > maxW && cur.Length > 0) { outp.Add(cur); cur = w; }
            else cur = t;
        }
        if (cur.Length > 0) outp.Add(cur);
        return outp;
    }

    static void TitleBar(Graphics g, string title, string right)
    {
        using (var bBar = new SolidBrush(LCD_BAR))
            g.FillRectangle(bBar, LX, LY, LW, 23);
        using (var fT = new Font("Segoe UI", 10f))
        using (var b = new SolidBrush(LCD_BARINK))
        using (var sfC = new StringFormat { Alignment = StringAlignment.Center })
        using (var sfR = new StringFormat { Alignment = StringAlignment.Far })
        {
            g.DrawString(title, fT, b, LX + LW / 2, LY + 3, sfC);
            if (right != null) g.DrawString(right, fT, b, LX + LW - 7, LY + 3, sfR);
        }
    }

    static void DrawMeasure(Graphics g, F f)
    {
        using (var fSm = new Font("Segoe UI", 9f))
        using (var fBig = new Font("Segoe UI Semibold", 31f))
        using (var fU = new Font("Segoe UI", 9f))
        using (var b = new SolidBrush(LCD_INK))
        using (var sfR = new StringFormat { Alignment = StringAlignment.Far })
        {
            for (int i = 0; i < f.Ticks; i++)
                g.FillRectangle(b, LX + 8 + i * 6, LY + 8, 3, 13);
            g.DrawString(f.Temp, fSm, b, LX + 30, LY + 6);

            string v = (f.Val.Length > 0) ? f.Val : "2.187";
            string u = (f.Unit.Length > 0) ? f.Unit : "ppm";
            g.DrawString(v, fBig, b, LX + LW - 40, LY + 36, sfR);
            g.DrawString(u, fU, b, LX + LW - 38, LY + 45);
            g.DrawString("O2", fU, b, LX + LW - 38, LY + 61);

            using (var pL = new Pen(LCD_TRACK, 1))
                g.DrawLine(pL, LX + 7, LY + 100, LX + LW - 7, LY + 100);
            // The left-hand label is normally the range-lock indication. When
            // the output is held (Force Output, Manual Output, or a calibration
            // freeze) the instrument writes OUT LOCK there instead, so a scene
            // can say msg=OUT LOCK and get the screen the operator really sees.
            g.DrawString((f.Msg != null && f.Msg.Length > 0) ? f.Msg : "Range Lock", fSm, b, LX + 8, LY + 104);
            g.DrawString(f.RangeTxt, fSm, b, LX + LW - 8, LY + 104, sfR);

            using (var bT = new SolidBrush(LCD_BAR))
            using (var bF = new SolidBrush(LCD_BG))
            {
                g.FillRectangle(bT, LX, LY + LH - 9, LW, 9);
                g.FillRectangle(bF, LX + (int)((LW - 10) * f.Pct / 100.0), LY + LH - 9, 10, 9);
            }
        }
    }

    // rows syntax:  label  |  label:value  |  label:value:*   |  (empty = blank line)
    static void DrawList(Graphics g, F f)
    {
        TitleBar(g, f.Title, f.TitleR);
        using (var fR = new Font("Segoe UI", 10f))
        using (var fA = new Font("Segoe UI", 8f))
        using (var b = new SolidBrush(LCD_INK))
        using (var sfR = new StringFormat { Alignment = StringAlignment.Far })
        using (var sfC = new StringFormat { Alignment = StringAlignment.Center })
        {
            for (int i = 0; i < f.Rows.Length && i < 6; i++)
            {
                string row = f.Rows[i];
                int y = LY + 29 + i * 19;
                if (row.Length == 0) continue;

                var seg = row.Split(':');
                string label = seg[0];
                string value = (seg.Length > 1 && seg[1].Length > 0) ? seg[1] : null;
                bool star = (seg.Length > 2 && seg[2] == "*") || (f.Star == i);

                if (f.Cur == i) g.DrawString(">", fR, b, LX + 8, y);

                if (f.Edit == i) {
                    var sz = g.MeasureString(label, fR);
                    using (var bF = new SolidBrush(LCD_BAR))
                        g.FillRectangle(bF, LX + 22, y, sz.Width + 6, sz.Height);
                    using (var bW = new SolidBrush(LCD_BG))
                        g.DrawString(label, fR, bW, LX + 24, y);
                } else {
                    g.DrawString(label, fR, b, LX + 24, y);
                }

                if (value != null) g.DrawString(value, fR, b, LX + LW - 22, y, sfR);
                if (star)          g.DrawString("*", fR, b, LX + LW - 16, y);

                string ar = null;
                if (i == 0 && (f.Arrows == "up" || f.Arrows == "both")) ar = "\u25B2";
                if (i == f.Rows.Length - 1 && (f.Arrows == "down" || f.Arrows == "both")) ar = "\u25BC";
                if (ar != null) g.DrawString(ar, fA, b, LX + LW / 2 - 6, y + 3, sfC);
            }
        }
    }

    static void DrawBigVal(Graphics g, F f)
    {
        TitleBar(g, f.Title, f.TitleR);
        using (var fBig = new Font("Segoe UI Semibold", 26f))
        using (var fU = new Font("Segoe UI", 10f))
        using (var fH = new Font("Segoe UI", 9f))
        using (var fS = new Font("Segoe UI", 9.5f))
        using (var b = new SolidBrush(LCD_INK))
        using (var sfC = new StringFormat { Alignment = StringAlignment.Center })
        using (var sfR = new StringFormat { Alignment = StringAlignment.Far })
        {
            float vw = g.MeasureString(f.Val, fBig).Width;
            float uw = g.MeasureString(f.Unit, fU).Width;
            float x0 = LX + (LW - (vw + 5 + uw)) / 2f;
            g.DrawString(f.Val, fBig, b, x0, LY + 36);
            g.DrawString(f.Unit, fU, b, x0 + vw + 4, LY + 54);

            if (f.Hint.Length > 0)
                g.DrawString(f.Hint, fH, b, LX + LW / 2, LY + 88, sfC);

            if (f.SoftL != null || f.SoftR != null) {
                using (var pL = new Pen(LCD_TRACK, 1))
                    g.DrawLine(pL, LX + 7, LY + LH - 22, LX + LW - 7, LY + LH - 22);
                if (f.SoftL != null) g.DrawString(f.SoftL, fS, b, LX + 9, LY + LH - 20);
                if (f.SoftR != null) g.DrawString(f.SoftR, fS, b, LX + LW - 9, LY + LH - 20, sfR);
            }
        }
    }

    static void DrawMsg(Graphics g, F f)
    {
        TitleBar(g, f.Title, f.TitleR);
        using (var fM = new Font("Segoe UI Semibold", 12f))
        using (var sfC = new StringFormat { Alignment = StringAlignment.Center })
        {
            var lines = f.Msg.Split(';');
            using (var bF = new SolidBrush(LCD_BAR))
                g.FillRectangle(bF, LX + 14, LY + 48, LW - 28, 20 + (lines.Length - 1) * 19);
            using (var bW = new SolidBrush(LCD_BARINK))
            {
                float y = LY + 50;
                foreach (var ln in lines) { g.DrawString(ln, fM, bW, LX + LW / 2, y, sfC); y += 19; }
            }
        }
    }

    static void DrawKeys(Graphics g, int key)
    {
        int kw = 58, kh = 26;
        int[] xs = { CX - 95, CX - 29, CX + 37 };
        int topY = CY + 76, downY = CY + 108;
        for (int i = 0; i < 3; i++) Key(g, xs[i], topY, kw, kh, (i == 0) ? 0 : ((i == 1) ? 1 : 2), key == i);
        Key(g, CX - 29, downY, kw, kh, 3, key == 3);
    }

    static GraphicsPath RoundRect(float x, float y, float w, float h, float r)
    {
        var p = new GraphicsPath();
        p.AddArc(x, y, r * 2, r * 2, 180, 90);
        p.AddArc(x + w - r * 2, y, r * 2, r * 2, 270, 90);
        p.AddArc(x + w - r * 2, y + h - r * 2, r * 2, r * 2, 0, 90);
        p.AddArc(x, y + h - r * 2, r * 2, r * 2, 90, 90);
        p.CloseFigure();
        return p;
    }

    static void Key(Graphics g, int x, int y, int w, int h, int dir, bool on)
    {
        using (var path = RoundRect(x, y, w, h, 5f))
        using (var b = new SolidBrush(on ? ACCENT : KEY))
            g.FillPath(b, path);

        float cx = x + w / 2f, cy = y + h / 2f, a = 7.5f, s = 0.74f;
        PointF[] p;
        if (dir == 0)      p = new[] { new PointF(cx - a, cy), new PointF(cx + a * s, cy - a), new PointF(cx + a * s, cy + a) };
        else if (dir == 2) p = new[] { new PointF(cx + a, cy), new PointF(cx - a * s, cy - a), new PointF(cx - a * s, cy + a) };
        else if (dir == 1) p = new[] { new PointF(cx, cy - a), new PointF(cx - a, cy + a * s), new PointF(cx + a, cy + a * s) };
        else               p = new[] { new PointF(cx, cy + a), new PointF(cx - a, cy - a * s), new PointF(cx + a, cy - a * s) };
        using (var bi = new SolidBrush(on ? Color.White : KEY_INK))
            g.FillPolygon(bi, p);
    }

    // ---------------- single still frame ----------------
    // Renders one frame with no caption, progress bar or header, cropped to the
    // instrument face. Used for the static menu pictures on the section pages.
    public static string Still(string scenePath, string outPath, int index)
    {
        var steps = Parse(scenePath);
        if (index < 0 || index >= steps.Count) index = 0;
        int cx0 = CX - R - 10, cy0 = CY - R - 10, cw = (R + 10) * 2, ch = (R + 10) * 2;
        using (var bmp = new Bitmap(W, H))
        using (var g = Graphics.FromImage(bmp))
        {
            Bare = true;
            DrawFrame(g, steps[index], 1);
            Bare = false;
            using (var crop = new Bitmap(cw, ch))
            using (var g2 = Graphics.FromImage(crop))
            {
                g2.Clear(BG);
                g2.DrawImage(bmp, new Rectangle(0, 0, cw, ch), cx0, cy0, cw, ch, GraphicsUnit.Pixel);
                crop.Save(outPath, System.Drawing.Imaging.ImageFormat.Png);
            }
        }
        var fi2 = new FileInfo(outPath);
        return outPath + "|" + cw + "x" + ch + "|" + fi2.Length;
    }


    // ---------------- quantize + GIF ----------------
    public static string Build(string scenePath, string outPath)
    {
        var steps = Parse(scenePath);
        int total = 1;
        foreach (var f in steps) if (f.Step > total) total = f.Step;

        var raw = new List<int[]>();
        var hist = new Dictionary<int, int>();

        foreach (var f in steps) {
            using (var bmp = new Bitmap(W, H))
            using (var g = Graphics.FromImage(bmp)) {
                DrawFrame(g, f, total);
                var px = new int[W * H];
                for (int y = 0; y < H; y++)
                    for (int x = 0; x < W; x++) {
                        int v = bmp.GetPixel(x, y).ToArgb() & 0xFFFFFF;
                        px[y * W + x] = v;
                        int c; hist.TryGetValue(v, out c); hist[v] = c + 1;
                    }
                raw.Add(px);
            }
        }

        var ordered = new List<KeyValuePair<int, int>>(hist);
        ordered.Sort((a, b) => b.Value.CompareTo(a.Value));
        // Fewer palette entries means longer runs of the same index, which is
        // what LZW actually compresses. The art is flat, so most of the 256
        // most frequent colours are antialiasing shades of a handful of base
        // colours. PalN is set from the command line so the trade can be seen.
        int n = Math.Min(PalN, ordered.Count);
        var pal = new int[256];
        for (int i = 0; i < n; i++) pal[i] = ordered[i].Key;
        for (int i = n; i < 256; i++) pal[i] = 0;

        var cache = new Dictionary<int, byte>();
        for (int i = 0; i < n; i++) if (!cache.ContainsKey(pal[i])) cache[pal[i]] = (byte)i;

        Func<int, byte> map = v => {
            byte idx;
            if (cache.TryGetValue(v, out idx)) return idx;
            int r = (v >> 16) & 255, gg = (v >> 8) & 255, bb = v & 255, best = 0, bd = int.MaxValue;
            for (int i = 0; i < n; i++) {
                int dr = ((pal[i] >> 16) & 255) - r, dg = ((pal[i] >> 8) & 255) - gg, db = (pal[i] & 255) - bb;
                int d = dr * dr + dg * dg + db * db;
                if (d < bd) { bd = d; best = i; }
            }
            cache[v] = (byte)best;
            return (byte)best;
        };

        using (var fs = new FileStream(outPath, FileMode.Create, FileAccess.Write))
        {
            byte[] hdr = { (byte)'G', (byte)'I', (byte)'F', (byte)'8', (byte)'9', (byte)'a' };
            fs.Write(hdr, 0, 6);
            W16(fs, W); W16(fs, H);
            fs.WriteByte(0xF7); fs.WriteByte(0); fs.WriteByte(0);
            for (int i = 0; i < 256; i++) {
                fs.WriteByte((byte)((pal[i] >> 16) & 255));
                fs.WriteByte((byte)((pal[i] >> 8) & 255));
                fs.WriteByte((byte)(pal[i] & 255));
            }
            byte[] loop = { 0x21, 0xFF, 0x0B, (byte)'N',(byte)'E',(byte)'T',(byte)'S',(byte)'C',(byte)'A',(byte)'P',(byte)'E',(byte)'2',(byte)'.',(byte)'0', 0x03, 0x01, 0x00, 0x00, 0x00 };
            fs.Write(loop, 0, loop.Length);

            // Only the rectangle that actually changed since the previous
            // frame needs to be stored. On these animations the instrument
            // body never moves and only the LCD redraws, which is about a
            // tenth of the canvas. The GCE already asks for disposal method 1
            // (leave the previous frame in place), so what the viewer shows is
            // identical to the pixel: this costs no quality at all.
            byte[] prev = null;
            for (int k = 0; k < raw.Count; k++) {
                var px = raw[k];
                var idxs = new byte[W * H];
                for (int i = 0; i < px.Length; i++) idxs[i] = map(px[i]);

                int x0 = 0, y0 = 0, x1 = W - 1, y1 = H - 1;
                if (prev != null) {
                    x0 = W; y0 = H; x1 = -1; y1 = -1;
                    for (int y = 0; y < H; y++) {
                        int row = y * W;
                        for (int x = 0; x < W; x++) {
                            if (idxs[row + x] != prev[row + x]) {
                                if (x < x0) x0 = x;
                                if (x > x1) x1 = x;
                                if (y < y0) y0 = y;
                                if (y > y1) y1 = y;
                            }
                        }
                    }
                    // a frame identical to the one before still needs a minimal
                    // image block, so the delay is honoured
                    if (x1 < 0) { x0 = 0; y0 = 0; x1 = 0; y1 = 0; }
                }
                int fw = x1 - x0 + 1, fh = y1 - y0 + 1;
                var sub = new byte[fw * fh];
                for (int y = 0; y < fh; y++)
                    Array.Copy(idxs, (y0 + y) * W + x0, sub, y * fw, fw);

                fs.WriteByte(0x21); fs.WriteByte(0xF9); fs.WriteByte(0x04);
                fs.WriteByte(0x04);
                W16(fs, steps[k].Delay);
                fs.WriteByte(0x00); fs.WriteByte(0x00);

                fs.WriteByte(0x2C);
                W16(fs, x0); W16(fs, y0); W16(fs, fw); W16(fs, fh);
                fs.WriteByte(0x00);
                Lzw(fs, sub, 8);

                prev = idxs;
            }
            fs.WriteByte(0x3B);
        }
        var fi = new FileInfo(outPath);
        return outPath + "|" + raw.Count + "|" + n + "|" + fi.Length + "|" + total;
    }

    static void W16(Stream s, int v) { s.WriteByte((byte)(v & 255)); s.WriteByte((byte)((v >> 8) & 255)); }

    static void Lzw(Stream fs, byte[] data, int minCodeSize)
    {
        fs.WriteByte((byte)minCodeSize);
        var outBytes = new List<byte>();
        int cur = 0, bits = 0;
        Action<int, int> put = (code, size) => {
            cur |= code << bits; bits += size;
            while (bits >= 8) { outBytes.Add((byte)(cur & 255)); cur >>= 8; bits -= 8; }
        };

        int clear = 1 << minCodeSize, end = clear + 1;
        int next = end + 1, codeSize = minCodeSize + 1, maxCode = (1 << codeSize) - 1;
        var dict = new Dictionary<int, int>();

        put(clear, codeSize);
        int prefix = data[0];
        for (int i = 1; i < data.Length; i++) {
            int c = data[i], key = (prefix << 8) | c, v;
            if (dict.TryGetValue(key, out v)) { prefix = v; continue; }
            put(prefix, codeSize);
            if (next > maxCode && codeSize < 12) { codeSize++; maxCode = (1 << codeSize) - 1; }
            if (next < 4096) {
                dict[key] = next++;
            } else {
                put(clear, codeSize);
                dict.Clear(); next = end + 1; codeSize = minCodeSize + 1; maxCode = (1 << codeSize) - 1;
            }
            prefix = c;
        }
        put(prefix, codeSize);
        put(end, codeSize);
        if (bits > 0) outBytes.Add((byte)(cur & 255));

        int off = 0;
        while (off < outBytes.Count) {
            int len = Math.Min(255, outBytes.Count - off);
            fs.WriteByte((byte)len);
            for (int i = 0; i < len; i++) fs.WriteByte(outBytes[off + i]);
            off += len;
        }
        fs.WriteByte(0x00);
    }
}
'@

Add-Type -TypeDefinition $code -ReferencedAssemblies 'System.Drawing' -ErrorAction Stop
if ($Still) {
  $res = [OxyGif]::Still((Resolve-Path $Scene).Path, $Out, $Frame)
  $p = $res.Split([char]124)
  "{0}  {1}  {2} bytes" -f $p[0], $p[1], $p[2]
} else {
  [OxyGif]::PalN = $Colours
  $res = [OxyGif]::Build((Resolve-Path $Scene).Path, $Out)
  $p = $res.Split([char]124)
  "{0}  frames {1}  colours {2}  steps {4}  {3} bytes ({5} KB)" -f $p[0], $p[1], $p[2], $p[3], $p[4], [math]::Round($p[3]/1KB)
}
