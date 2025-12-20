using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;
using Microsoft.EntityFrameworkCore;

namespace TempoAPI.Models;

[Table("empleado")]
public partial class Empleado
{
    [Key]
    [Column("cedula_empleado")]
    [StringLength(10)]
    public string CedulaEmpleado { get; set; } = null!;

    [Column("nombre_empleado")]
    [StringLength(100)]
    public string NombreEmpleado { get; set; } = null!;

    [Column("cargo_empleado")]
    [StringLength(100)]
    public string CargoEmpleado { get; set; } = null!;

    [Column("area_empleado")]
    [StringLength(100)]
    public string AreaEmpleado { get; set; } = null!;

    [Column("estado")]
    public bool Estado { get; set; }

    [Column("id_rol")]
    public int IdRol { get; set; }

    [InverseProperty("CedulaOperarioNavigation")]
    public virtual ICollection<Asignacion> AsignacionCedulaOperarioNavigations { get; set; } = new List<Asignacion>();

    [InverseProperty("CedulaSupervisorNavigation")]
    public virtual ICollection<Asignacion> AsignacionCedulaSupervisorNavigations { get; set; } = new List<Asignacion>();

    [InverseProperty("CedulaEmpleadoNavigation")]
    public virtual Autenticacion? Autenticacion { get; set; }

    [ForeignKey("IdRol")]
    [InverseProperty("Empleados")]
    public virtual Rol IdRolNavigation { get; set; } = null!;

    [InverseProperty("CedulaSupervisorNavigation")]
    public virtual ICollection<RegistroProduccion> RegistroProduccions { get; set; } = new List<RegistroProduccion>();
}
