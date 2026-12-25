// Virtual Typer plugin (QuickJS / Mode B).
// Runs in <1ms with zero external processes or PowerShell/C# compilation.

function normalizeText(text) {
  if (typeof text !== "string" || text.length === 0) {
    throw new Error("没有可输入的文本");
  }
  return text
    .replace(/\r\n/g, "\n")
    .replace(/[\r\u0085\u2028\u2029]/g, "\n");
}

function prepareTokens(text, opts) {
  let s = normalizeText(text);
  if (opts.trim_trailing_newline) {
    s = s.replace(/\n+$/g, "");
  }
  const tokens = [];
  for (const ch of s) {
    const code = ch.codePointAt(0);
    if (
      opts.strip_control_chars &&
      ((code < 0x20 && ch !== "\n" && ch !== "\t") || code === 0x7f)
    ) {
      continue;
    }
    if (
      opts.strip_zero_width &&
      (code === 0xfeff ||
        (code >= 0x200b && code <= 0x200f) ||
        (code >= 0x202a && code <= 0x202e) ||
        code === 0x2060 ||
        (code >= 0x2066 && code <= 0x2069))
    ) {
      continue;
    }
    if (ch === "\n") {
      switch (opts.newline_mode) {
        case "shift_enter":
          tokens.push({ kind: "shift_enter" });
          break;
        case "filter_out":
          break;
        case "replace_space":
          tokens.push({ kind: "char", ch: " " });
          break;
        default:
          tokens.push({ kind: "enter" });
          break;
      }
    } else if (ch === "\t") {
      switch (opts.tab_mode) {
        case "spaces":
          for (let i = 0; i < 4; i++) tokens.push({ kind: "char", ch: " " });
          break;
        case "filter_out":
          break;
        default:
          tokens.push({ kind: "tab" });
          break;
      }
    } else {
      tokens.push({ kind: "char", ch });
    }
  }
  if (tokens.length === 0) {
    throw new Error("过滤敏感字符后没有可输入的文本");
  }
  if (tokens.length > 200000) {
    throw new Error("文本超过 100,000 个字符");
  }
  return tokens;
}

function resolveOptions(ctx) {
  const s = (ctx && ctx.settings) || {};
  const opts = {
    newline_mode: s.newline_mode || "normal",
    tab_mode: s.tab_mode || "normal",
    strip_control_chars: s.strip_control_chars !== false,
    strip_zero_width: s.strip_zero_width !== false,
    trim_trailing_newline: Boolean(s.trim_trailing_newline),
    unicode_mode: s.unicode_mode || "unicode_direct",
    focus_loss_mode: s.focus_loss_mode || "stop",
    typing_compat_mode: s.typing_compat_mode || "smart",
    delay_ms: Number(
      ctx && ctx.delay_ms !== undefined && ctx.delay_ms !== null
        ? ctx.delay_ms
        : s.delay_ms !== undefined
          ? s.delay_ms
          : 4
    ),
  };
  if (!Number.isFinite(opts.delay_ms)) opts.delay_ms = 4;
  opts.delay_ms = Math.max(0, Math.min(200, Math.round(opts.delay_ms)));
  if (ctx && ctx.action_id === "type_clipboard_safe") {
    opts.newline_mode = "shift_enter";
    opts.tab_mode = "spaces";
    opts.strip_control_chars = true;
    opts.strip_zero_width = true;
    opts.trim_trailing_newline = true;
  }
  return opts;
}

globalThis.prepareTokens = prepareTokens;
globalThis.onAction = function (ctx) {
  const actionId = (ctx && ctx.action_id) || "";
  if (actionId !== "type_clipboard" && actionId !== "type_clipboard_safe") {
    throw new Error("未知的虚拟敲字动作：" + actionId);
  }
  const opts = resolveOptions(ctx);
  const hasExplicit = ctx && Object.prototype.hasOwnProperty.call(ctx, "text") && typeof ctx.text === "string";
  const text = hasExplicit ? ctx.text : wb.clipboard.readText();
  if (!text) {
    throw new Error("剪贴板为空、被占用或文本过长");
  }
  const tokens = prepareTokens(text, opts);
  const outcome = wb.input.typeTokens({
    hwnd: (ctx && Number(ctx.hwnd)) || 0,
    tokens,
    delay_ms: opts.delay_ms,
    unicode_mode: opts.unicode_mode,
    focus_loss_mode: opts.focus_loss_mode,
    typing_compat_mode: opts.typing_compat_mode,
  });
  if (outcome.aborted) {
    throw new Error("已中止，已确认投递 " + outcome.chars_typed + " 个字符");
  }
  return { toast: "已输入 " + outcome.chars_typed + " 个字符" };
};
