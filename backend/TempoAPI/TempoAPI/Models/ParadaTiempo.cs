using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;
using Microsoft.EntityFrameworkCore;

namespace TempoAPI.Models;

[Table("parada_tiempo")]
public partial class ParadaTiempo
{
    [Key]
    [Column("id_parada")]
    public long IdParada { get; set; }

    [Column("id_proceso")]
    public long IdProceso { get; set; }

    [Column("motivo")]
    [StringLength(50)]
    public string Motivo { get; set; } = null!;

    [Column("inicio_parada", TypeName = "timestamp without time zone")]
    public DateTime InicioParada { get; set; }

    [Column("fin_parada", TypeName = "timestamp without time zone")]
    public DateTime? FinParada { get; set; }

    [ForeignKey("IdProceso")]
    [InverseProperty("ParadaTiempos")]
    public virtual TiempoOperario IdProcesoNavigation { get; set; } = null!;
}
