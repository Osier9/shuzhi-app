export function ok(res, data = null, message = 'ok') {
  return res.status(200).json({ code: 0, message, data });
}

export function fail(res, status, code, message, data = null) {
  return res.status(status).json({ code, message, data });
}
