using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;
using Microsoft.EntityFrameworkCore;

namespace TempoAPI.Models;

[Table("tiempo_maquina")]
public partial class TiempoMaquina
{
    [Key]
    [Column("id_tiempo_maquina")]
    public long IdTiempoMaquina { get; set; }

    [Column("codigo_recurso")]
    [StringLength(50)]
    public string CodigoRecurso { get; set; } = null!;

    [Column("docentry_orden")]
    public int DocentryOrden { get; set; }

    [Column("id_asignacion_responsable")]
    public long? IdAsignacionResponsable { get; set; }

    [Column("inicio_maquina", TypeName = "timestamp without time zone")]
    public DateTime InicioMaquina { get; set; }

    [Column("fin_maquina", TypeName = "timestamp without time zone")]
    public DateTime? FinMaquina { get; set; }

    [Column("duracion_hora")]
    [Precision(5, 2)]
    public decimal? DuracionHora { get; set; }

    [ForeignKey("CodigoRecurso, DocentryOrden")]
    [InverseProperty("TiempoMaquinas")]
    public virtual Recurso Recurso { get; set; } = null!;
}
