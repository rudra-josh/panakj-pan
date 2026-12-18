function isDeliveryAvailable(pincode, city = null) {
  const envPins = (process.env.DELIVERY_PINS || '364710')
    .split(',')
    .map(x => x.trim())
    .filter(Boolean);

  const allowed = envPins.length > 0 ? envPins : ['364710'];
  const pinValid = allowed.includes(String(pincode || '').trim());
  if (!pinValid) return false;

  if (city !== null && city !== undefined) {
    const cleanCity = String(city).trim().toLowerCase();
    if (cleanCity !== 'botad') return false;
  }

  return true;
}

module.exports = { isDeliveryAvailable };

