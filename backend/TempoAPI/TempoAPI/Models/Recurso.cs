using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;
using Microsoft.EntityFrameworkCore;

namespace TempoAPI.Models;

[PrimaryKey("CodigoRecurso", "DocentryOrden")]
[Table("recurso")]
public partial class Recurso
{
    [Key]
    [Column("codigo_recurso")]
    [StringLength(50)]
    public string CodigoRecurso { get; set; } = null!;

    [Key]
    [Column("docentry_orden")]
    public int DocentryOrden { get; set; }

    [Column("descripcion_recurso")]
    [StringLength(200)]
    public string? DescripcionRecurso { get; set; }

    [Column("unidad_medida")]
    [StringLength(100)]
    public string? UnidadMedida { get; set; }

    [ForeignKey("DocentryOrden")]
    [InverseProperty("Recursos")]
    public virtual Orden DocentryOrdenNavigation { get; set; } = null!;

    [InverseProperty("Recurso")]
    public virtual ICollection<TiempoMaquina> TiempoMaquinas { get; set; } = new List<TiempoMaquina>();
}
