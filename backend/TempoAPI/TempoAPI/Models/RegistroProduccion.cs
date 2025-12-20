using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;
using Microsoft.EntityFrameworkCore;

namespace TempoAPI.Models;

[Table("registro_produccion")]
public partial class RegistroProduccion
{
    [Key]
    [Column("id_produccion")]
    public long IdProduccion { get; set; }

    [Column("docentry_orden")]
    public int DocentryOrden { get; set; }

    [Column("cedula_supervisor")]
    [StringLength(10)]
    public string CedulaSupervisor { get; set; } = null!;

    [Column("fecha_registro")]
    public DateOnly? FechaRegistro { get; set; }

    [Column("cantidad_producida")]
    [Precision(12, 3)]
    public decimal? CantidadProducida { get; set; }

    [Column("operarios_involucrados_inicio")]
    public int? OperariosInvolucradosInicio { get; set; }

    [Column("operarios_involucrados_fin")]
    public int? OperariosInvolucradosFin { get; set; }

    [Column("horas_totales")]
    [Precision(10, 2)]
    public decimal? HorasTotales { get; set; }

    [ForeignKey("CedulaSupervisor")]
    [InverseProperty("RegistroProduccions")]
    public virtual Empleado CedulaSupervisorNavigation { get; set; } = null!;

    [ForeignKey("DocentryOrden")]
    [InverseProperty("RegistroProduccions")]
    public virtual Orden DocentryOrdenNavigation { get; set; } = null!;
}
