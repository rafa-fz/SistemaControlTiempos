using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;
using Microsoft.EntityFrameworkCore;

namespace TempoAPI.Models;

[Table("asignacion")]
public partial class Asignacion
{
    [Key]
    [Column("id_asignacion")]
    public long IdAsignacion { get; set; }

    [Column("cedula_operario")]
    [StringLength(10)]
    public string CedulaOperario { get; set; } = null!;

    [Column("cedula_supervisor")]
    [StringLength(10)]
    public string CedulaSupervisor { get; set; } = null!;

    [Column("docentry_orden")]
    public int DocentryOrden { get; set; }

    [Column("estado_asignacion")]
    [StringLength(20)]
    public string EstadoAsignacion { get; set; } = null!;

    [Column("fecha_asignacion", TypeName = "timestamp without time zone")]
    public DateTime FechaAsignacion { get; set; }

    [Column("actividad")]
    [StringLength(100)]
    public string? Actividad { get; set; }

    [ForeignKey("CedulaOperario")]
    [InverseProperty("AsignacionCedulaOperarioNavigations")]
    public virtual Empleado CedulaOperarioNavigation { get; set; } = null!;

    [ForeignKey("CedulaSupervisor")]
    [InverseProperty("AsignacionCedulaSupervisorNavigations")]
    public virtual Empleado CedulaSupervisorNavigation { get; set; } = null!;

    [ForeignKey("DocentryOrden")]
    [InverseProperty("Asignacions")]
    public virtual Orden DocentryOrdenNavigation { get; set; } = null!;

    [InverseProperty("IdAsignacionNavigation")]
    public virtual ICollection<TiempoOperario> TiempoOperarios { get; set; } = new List<TiempoOperario>();
}
