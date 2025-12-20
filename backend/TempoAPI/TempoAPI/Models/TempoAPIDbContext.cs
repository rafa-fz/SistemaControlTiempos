using System;
using System.Collections.Generic;
using Microsoft.EntityFrameworkCore;

namespace TempoAPI.Models;

public partial class TempoAPIDbContext : DbContext
{
    public TempoAPIDbContext()
    {
    }

    public TempoAPIDbContext(DbContextOptions<TempoAPIDbContext> options)
        : base(options)
    {
    }

    public virtual DbSet<Asignacion> Asignacions { get; set; }

    public virtual DbSet<Autenticacion> Autenticacions { get; set; }

    public virtual DbSet<Empleado> Empleados { get; set; }

    public virtual DbSet<Orden> Ordens { get; set; }

    public virtual DbSet<ParadaTiempo> ParadaTiempos { get; set; }

    public virtual DbSet<Recurso> Recursos { get; set; }

    public virtual DbSet<RegistroProduccion> RegistroProduccions { get; set; }

    public virtual DbSet<Rol> Rols { get; set; }

    public virtual DbSet<TiempoMaquina> TiempoMaquinas { get; set; }

    public virtual DbSet<TiempoOperario> TiempoOperarios { get; set; }

    protected override void OnConfiguring(DbContextOptionsBuilder optionsBuilder)
#warning To protect potentially sensitive information in your connection string, you should move it out of source code. You can avoid scaffolding the connection string by using the Name= syntax to read it from configuration - see https://go.microsoft.com/fwlink/?linkid=2131148. For more guidance on storing connection strings, see https://go.microsoft.com/fwlink/?LinkId=723263.
        => optionsBuilder.UseNpgsql("Host=localhost;Port=5432;Database=FARBIO_TEMPO_DEV;Username=postgres;Password=TEMPO2025;SSL Mode=Disable");

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        modelBuilder.Entity<Asignacion>(entity =>
        {
            entity.HasKey(e => e.IdAsignacion).HasName("asignacion_pkey");

            entity.Property(e => e.EstadoAsignacion).HasDefaultValueSql("'ACTIVO'::character varying");
            entity.Property(e => e.FechaAsignacion).HasDefaultValueSql("CURRENT_TIMESTAMP");

            entity.HasOne(d => d.CedulaOperarioNavigation).WithMany(p => p.AsignacionCedulaOperarioNavigations)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("fk_asig_oper");

            entity.HasOne(d => d.CedulaSupervisorNavigation).WithMany(p => p.AsignacionCedulaSupervisorNavigations)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("fk_asig_sup");

            entity.HasOne(d => d.DocentryOrdenNavigation).WithMany(p => p.Asignacions)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("fk_asig_orden");
        });

        modelBuilder.Entity<Autenticacion>(entity =>
        {
            entity.HasKey(e => e.CedulaEmpleado).HasName("autenticacion_pkey");

            entity.Property(e => e.Estado).HasDefaultValue(true);
            entity.Property(e => e.FechaCreacionContrasena).HasDefaultValueSql("CURRENT_TIMESTAMP");
            entity.Property(e => e.IntentosFallidos).HasDefaultValue((short)0);

            entity.HasOne(d => d.CedulaEmpleadoNavigation).WithOne(p => p.Autenticacion).HasConstraintName("fk_auth_emp");
        });

        modelBuilder.Entity<Empleado>(entity =>
        {
            entity.HasKey(e => e.CedulaEmpleado).HasName("empleado_pkey");

            entity.Property(e => e.Estado).HasDefaultValue(true);
            //entity.Property(e => e.FechaRegistro).HasDefaultValueSql("CURRENT_TIMESTAMP");
        });

        modelBuilder.Entity<Orden>(entity =>
        {
            entity.HasKey(e => e.DocentryOrden).HasName("orden_pkey");

            entity.Property(e => e.DocentryOrden).ValueGeneratedNever();
            entity.Property(e => e.EstadoOrden).HasDefaultValueSql("'PENDIENTE'::character varying");
            entity.Property(e => e.NumeroOperarios).HasDefaultValue((short)0);
        });

        modelBuilder.Entity<ParadaTiempo>(entity =>
        {
            entity.HasKey(e => e.IdParada).HasName("parada_tiempo_pkey");

            entity.HasOne(d => d.IdProcesoNavigation).WithMany(p => p.ParadaTiempos)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("fk_parada_proc");
        });

        modelBuilder.Entity<Recurso>(entity =>
        {
            entity.HasKey(e => new { e.CodigoRecurso, e.DocentryOrden }).HasName("pk_recurso");

            entity.HasOne(d => d.DocentryOrdenNavigation).WithMany(p => p.Recursos)
                .OnDelete(DeleteBehavior.Restrict)
                .HasConstraintName("fk_recurso_orden");
        });

        modelBuilder.Entity<RegistroProduccion>(entity =>
        {
            entity.HasKey(e => e.IdProduccion).HasName("registro_produccion_pkey");

            entity.Property(e => e.FechaRegistro).HasDefaultValueSql("CURRENT_DATE");

            entity.HasOne(d => d.CedulaSupervisorNavigation).WithMany(p => p.RegistroProduccions)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("fk_reg_sup");

            entity.HasOne(d => d.DocentryOrdenNavigation).WithMany(p => p.RegistroProduccions)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("fk_reg_orden");
        });

        modelBuilder.Entity<Rol>(entity =>
        {
            entity.HasKey(e => e.IdRol).HasName("rol_pkey");

            //entity.HasOne(d => d.CedulaEmpleadoNavigation).WithMany(p => p.Rols).HasConstraintName("fk_rol_emp");
        });

        modelBuilder.Entity<TiempoMaquina>(entity =>
        {
            entity.HasKey(e => e.IdTiempoMaquina).HasName("tiempo_maquina_pkey");

            entity.HasOne(d => d.Recurso).WithMany(p => p.TiempoMaquinas)
                .OnDelete(DeleteBehavior.Restrict)
                .HasConstraintName("fk_tmaq_recurso");
        });

        modelBuilder.Entity<TiempoOperario>(entity =>
        {
            entity.HasKey(e => e.IdProceso).HasName("tiempo_operario_pkey");

            entity.HasOne(d => d.IdAsignacionNavigation).WithMany(p => p.TiempoOperarios)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("fk_tiempo_asig");
        });

        OnModelCreatingPartial(modelBuilder);
    }

    partial void OnModelCreatingPartial(ModelBuilder modelBuilder);
}
