// VDI USB peripheral guard plugin (QuickJS / Mode B).
// Runs in a lightweight host thread with zero external PowerShell processes.

function hasFailedReturn(lines) {
  if (!lines) return false;
  let device = null;
  let errorSeen = false;
  let failed = false;
  for (const line of lines.split(/\r?\n/)) {
    const idx = line.indexOf("USB device (");
    if (idx >= 0) {
      const tail = line.slice(idx + 12);
      const end = tail.indexOf(
        ") is hot-plugged to local desktop, and local desktop allows use of it"
      );
      if (end >= 0) {
        device = tail.slice(0, end);
        errorSeen = false;
        failed = false;
        continue;
      }
    }
    if (line.includes("DoUsbUnHookByPDO:") && line.includes("failed !!87{")) {
      errorSeen = true;
    } else if (
      errorSeen &&
      line.includes("is filtered by map rule!!do not redirect!") &&
      device &&
      line.includes(device)
    ) {
      failed = true;
    }
  }
  return failed;
}

let prevKey = null;
let lastState = null;

function pollWith(deviceResult, readLog) {
  const currentKey = deviceResult.ok
    ? "ok:" + (deviceResult.ids || []).join("|")
    : "err:" + deviceResult.code;
  let stateKey = lastState;
  let output = null;

  if (!deviceResult.ok) {
    stateKey = "unavail:" + deviceResult.code;
    output = {
      error: "无法查询本机 USB 设备（配置管理器错误 " + deviceResult.code + "）",
      hud: "warning",
    };
  } else if (!deviceResult.ids || deviceResult.ids.length === 0) {
    stateKey = "clear";
    output = { status: "未检测到深信服 USB 代理设备" };
  } else if (prevKey !== currentKey) {
    stateKey = "checking:" + deviceResult.ids.length;
    output = { status: "正在确认 USB 设备是否回到本机…" };
  } else if (lastState && lastState.startsWith("checking:")) {
    const failed = hasFailedReturn(readLog());
    stateKey = "held:" + deviceResult.ids.length + ":" + failed;
    if (failed) {
      output = {
        error: "USB 仍由深信服占用，近期归还本机失败（错误 87）。请检查客户端 USB 驱动。",
        hud: "warning",
      };
    } else {
      output = {
        status:
          deviceResult.ids.length + " 个 USB 设备由深信服接管，请在 VDI 的 USB 设备管理中核对归属",
      };
    }
  }

  prevKey = currentKey;
  if (stateKey !== lastState && output !== null) {
    lastState = stateKey;
    return output;
  }
  return null;
}

globalThis.hasFailedReturn = hasFailedReturn;
globalThis.pollWith = pollWith;
globalThis.onPoll = function () {
  const dev = wb.device.listByService("sfvusb");
  return pollWith(dev, function () {
    const appData = wb.env("APPDATA");
    if (!appData) return null;
    return wb.fs.readLatestTail(
      appData + "\\Sangfor\\VDI\\Log",
      "SangforLog",
      ".log",
      300,
      32768
    );
  });
};
