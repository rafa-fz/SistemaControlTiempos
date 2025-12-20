using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;
using Microsoft.EntityFrameworkCore;

namespace TempoAPI.Models;

[Table("autenticacion")]
public partial class Autenticacion
{
    [Key]
    [Column("cedula_empleado")]
    [StringLength(10)]
    public string CedulaEmpleado { get; set; } = null!;

    [Column("contrasena_hash")]
    [StringLength(255)]
    public string ContrasenaHash { get; set; } = null!;

    [Column("fecha_creacion_contrasena", TypeName = "timestamp without time zone")]
    public DateTime? FechaCreacionContrasena { get; set; }

    [Column("fecha_actualizacion_contrasena", TypeName = "timestamp without time zone")]
    public DateTime? FechaActualizacionContrasena { get; set; }

    [Column("fecha_ultimo_acceso", TypeName = "timestamp without time zone")]
    public DateTime? FechaUltimoAcceso { get; set; }

    [Column("intentos_fallidos")]
    public short? IntentosFallidos { get; set; }

    [Column("estado")]
    public bool? Estado { get; set; }

    [ForeignKey("CedulaEmpleado")]
    [InverseProperty("Autenticacion")]
    public virtual Empleado CedulaEmpleadoNavigation { get; set; } = null!;
}
