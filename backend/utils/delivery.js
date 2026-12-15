function isDeliveryAvailable(pincode) {
  const envPins = (process.env.DELIVERY_PINS || '364710')
    .split(',')
    .map(x => x.trim())
    .filter(Boolean);

  const allowed = envPins.length > 0 ? envPins : ['364710'];
  return allowed.includes(String(pincode).trim());
}

module.exports = { isDeliveryAvailable };

