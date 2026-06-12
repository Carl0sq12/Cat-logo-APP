String obtenerImagenAsset(String tipo) {
  const tiposValidos = [
    'laptop',
    'headphones',
    'watch',
    'camera',
    'keyboard',
    'mouse',
  ];

  if (tiposValidos.contains(tipo)) {
    return 'assets/images/$tipo.jpg';
  }
  return 'assets/images/default.jpg';
}