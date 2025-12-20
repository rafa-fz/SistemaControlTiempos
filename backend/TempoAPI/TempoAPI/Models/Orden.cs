using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;
using Microsoft.EntityFrameworkCore;

namespace TempoAPI.Models;

[Table("orden")]
public partial class Orden
{
    [Key]
    [Column("docentry_orden")]
    public int DocentryOrden { get; set; }

    [Column("docnum_orden")]
    [StringLength(20)]
    public string DocnumOrden { get; set; } = null!;

    [Column("codigo_producto")]
    [StringLength(50)]
    public string CodigoProducto { get; set; } = null!;

    [Column("descripcion_producto")]
    [StringLength(200)]
    public string DescripcionProducto { get; set; } = null!;

    [Column("almacen_producto")]
    [StringLength(100)]
    public string AlmacenProducto { get; set; } = null!;

    [Column("lote_producto")]
    [StringLength(20)]
    public string LoteProducto { get; set; } = null!;

    [Column("cantidad_planificada")]
    [Precision(19, 6)]
    public decimal CantidadPlanificada { get; set; }

    [Column("estado_orden")]
    [StringLength(20)]
    public string EstadoOrden { get; set; } = null!;

    [Column("numero_operarios")]
    public short? NumeroOperarios { get; set; }

    [Column("fecha_creacion", TypeName = "timestamp without time zone")]
    public DateTime FechaCreacion { get; set; }

    [InverseProperty("DocentryOrdenNavigation")]
    public virtual ICollection<Asignacion> Asignacions { get; set; } = new List<Asignacion>();

    [InverseProperty("DocentryOrdenNavigation")]
    public virtual ICollection<Recurso> Recursos { get; set; } = new List<Recurso>();

    [InverseProperty("DocentryOrdenNavigation")]
    public virtual ICollection<RegistroProduccion> RegistroProduccions { get; set; } = new List<RegistroProduccion>();
}
