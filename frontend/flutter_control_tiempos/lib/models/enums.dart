
/// Áreas de producción de FARBIOPHARMA
enum AreaProduccion {
  veterinaria('Veterinaria'),
  humana('Humana'),
  biologicos('Biologicos'),
  carmen('PLANTA EL CARMEN');

  final String valor;
  const AreaProduccion(this.valor);

  static AreaProduccion fromString(String str) {
    switch (str.toLowerCase()) {
      case 'PRODUCCIÓN VETERINARIA':
        return AreaProduccion.veterinaria;
      case 'PRODUCCIÓN HUMANA':
        return AreaProduccion.humana;
      case 'PRODUCCIÓN BIOLÓGICOS':
        return AreaProduccion.biologicos;
      default:
        return AreaProduccion.carmen;
    }
  }

  String get displayName {
    switch (this) {
      case AreaProduccion.veterinaria:
        return 'Veterinaria';
      case AreaProduccion.humana:
        return 'Humana';
      case AreaProduccion.biologicos:
        return 'Biológicos';
      case AreaProduccion.carmen:
        return 'PLANTA EL CARMEN';
    }
  }
}

/// Roles de empleado en el sistema
enum RolEmpleado {
  administrador(1),
  supervisor(2),
  operario(3);

  final int valor;
  const RolEmpleado(this.valor);

  static RolEmpleado fromString(int rol) {
    switch (rol) {
      case 1:
        return RolEmpleado.administrador;
      case 2:
        return RolEmpleado.supervisor;
      case 3:
        return RolEmpleado.operario;
      default:
        return RolEmpleado.operario;
    }
  }

  String get displayName {
    switch (this) {
      case RolEmpleado.administrador:
        return 'Administrador';
      case RolEmpleado.supervisor:
        return 'Supervisor';
      case RolEmpleado.operario:
        return 'Operario';
    }
  }
}

/// Estados de orden de producción
enum EstadoOrden {
  pendiente('pendiente'),
  asignado('asignado'),
  enProceso('en_proceso'),
  completado('completado');

  final String valor;
  const EstadoOrden(this.valor);

  static EstadoOrden fromString(String str) {
    switch (str.toLowerCase()) {
      case 'pendiente':
        return EstadoOrden.pendiente;
      case 'asignado':
        return EstadoOrden.asignado;
      case 'en_proceso':
        return EstadoOrden.enProceso;
      case 'completado':
        return EstadoOrden.completado;
      default:
        return EstadoOrden.pendiente;
    }
  }

  String get displayName {
    switch (this) {
      case EstadoOrden.pendiente:
        return 'Pendiente';
      case EstadoOrden.asignado:
        return 'Asignado';
      case EstadoOrden.enProceso:
        return 'En Proceso';
      case EstadoOrden.completado:
        return 'Completado';
    }
  }
}

/// Prioridades de orden
enum PrioridadOrden {
  baja('baja'),
  normal('normal'),
  alta('alta'),
  urgente('urgente');

  final String valor;
  const PrioridadOrden(this.valor);

  static PrioridadOrden fromString(String str) {
    switch (str.toLowerCase()) {
      case 'baja':
        return PrioridadOrden.baja;
      case 'normal':
        return PrioridadOrden.normal;
      case 'alta':
        return PrioridadOrden.alta;
      case 'urgente':
        return PrioridadOrden.urgente;
      default:
        return PrioridadOrden.normal;
    }
  }

  String get displayName {
    switch (this) {
      case PrioridadOrden.baja:
        return 'Baja';
      case PrioridadOrden.normal:
        return 'Normal';
      case PrioridadOrden.alta:
        return 'Alta';
      case PrioridadOrden.urgente:
        return 'Urgente';
    }
  }
}
