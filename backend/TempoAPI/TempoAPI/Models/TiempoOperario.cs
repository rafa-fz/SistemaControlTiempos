using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;
using Microsoft.EntityFrameworkCore;

namespace TempoAPI.Models;

[Table("tiempo_operario")]
public partial class TiempoOperario
{
    [Key]
    [Column("id_proceso")]
    public long IdProceso { get; set; }

    [Column("id_asignacion")]
    public long IdAsignacion { get; set; }

    [Column("inicio_cronometro", TypeName = "timestamp without time zone")]
    public DateTime InicioCronometro { get; set; }

    [Column("fin_cronometro", TypeName = "timestamp without time zone")]
    public DateTime? FinCronometro { get; set; }

    [Column("duracion_hora")]
    [Precision(10, 2)]
    public decimal? DuracionHora { get; set; }

    [ForeignKey("IdAsignacion")]
    [InverseProperty("TiempoOperarios")]
    public virtual Asignacion IdAsignacionNavigation { get; set; } = null!;

    [InverseProperty("IdProcesoNavigation")]
    public virtual ICollection<ParadaTiempo> ParadaTiempos { get; set; } = new List<ParadaTiempo>();
}
