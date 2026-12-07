enum EstadoDiferencia {
  sinComparar,
  cuadra,
  sobrante,
  faltante;

  factory EstadoDiferencia.desde(int? diferenciaCentavos) {
    if (diferenciaCentavos == null) return EstadoDiferencia.sinComparar;
    if (diferenciaCentavos == 0) return EstadoDiferencia.cuadra;
    return diferenciaCentavos > 0
        ? EstadoDiferencia.sobrante
        : EstadoDiferencia.faltante;
  }
}
