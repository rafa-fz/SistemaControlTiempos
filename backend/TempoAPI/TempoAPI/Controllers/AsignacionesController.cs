using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using TempoAPI.Models;
using TempoAPI.DTOs;
using System.Text.Json;

namespace TempoAPI.Controllers
{
    [Route("api/v1/[controller]")] // <--- CAMBIO CLAVE: Agregado 'v1'
    [ApiController]
    public class AsignacionesController : ControllerBase
    {
        private readonly TempoAPIDbContext _context;

        public AsignacionesController(TempoAPIDbContext context)
        {
            _context = context;
        }

        // GET: api/Asignaciones/operarios-disponibles
        // Trae lista de empleados con rol OPERARIO para llenar el combo
        [HttpGet("operarios-disponibles")]
        public async Task<IActionResult> GetOperariosDisponibles()
        {
            // Asumimos que el rol se guarda en la tabla Rol o filtramos por Cargo
            // Ajusta el filtro según tus datos reales
            var operarios = await _context.Empleados
                .Where(e => e.Estado == true && e.IdRol == 3) // Solo activos
                .Select(e => new
                {
                    Cedula = e.CedulaEmpleado,
                    Nombre = e.NombreEmpleado,
                    Cargo = e.CargoEmpleado,
                    Area = e.AreaEmpleado
                })
                .ToListAsync();

            return Ok(operarios);
        }

        // GET: api/Asignaciones/por-orden/{docEntry}
        [HttpGet("por-orden/{docEntry}")]
        public async Task<IActionResult> GetAsignados(int docEntry)
        {
            var asignados = await _context.Asignacions
                .Where(a => a.DocentryOrden == docEntry && a.EstadoAsignacion == "ACTIVO")
                .Include(a => a.CedulaOperarioNavigation)
                .Select(a => new
                {
                    IdAsignacion = a.IdAsignacion,
                    Cedula = a.CedulaOperario,
                    Nombre = a.CedulaOperarioNavigation.NombreEmpleado,
                    HoraInicio = a.FechaAsignacion,
                    Actividad = a.Actividad,
                    area = a.CedulaOperarioNavigation.AreaEmpleado
                })
                .ToListAsync();

            return Ok(asignados);
        }

        // GET: api/v1/Asignaciones/calendario?mes=12&anio=2025&area=PRODUCCION VETERINARIA
        [HttpGet("calendario")]
        public async Task<IActionResult> GetAsignacionesCalendario([FromQuery] int mes, [FromQuery] int anio, [FromQuery] string? areaSup)
        {
            var query = _context.Asignacions
                .Include(a => a.DocentryOrdenNavigation)
                .Include(a => a.CedulaOperarioNavigation)
                .Include(a => a.CedulaSupervisorNavigation)
                .Where(a => a.FechaAsignacion.Month == mes &&
                            a.FechaAsignacion.Year == anio &&
                            a.CedulaSupervisorNavigation.AreaEmpleado == areaSup);

            //if (!string.IsNullOrEmpty(cedulaSup))
            //{
            //    // Filtramos por el área del OPERARIO asignado
            //    query = query.Where(a => a.CedulaSupervisorNavigation.CedulaEmpleado == cedulaSup);
            //}

            var asignaciones = await query
                .OrderByDescending(o => o.DocentryOrdenNavigation.DocnumOrden)
                .Select(a => new
                {
                    Id = a.IdAsignacion,
                    Titulo = $"OP #{a.DocentryOrdenNavigation.DocnumOrden} - {a.Actividad}",
                    Descripcion = $"{a.DocentryOrdenNavigation.DescripcionProducto} ({a.CedulaOperarioNavigation.NombreEmpleado} - {a.CedulaOperarioNavigation.AreaEmpleado})",
                    Fecha = a.FechaAsignacion,
                    Asignado = $"Asignado por: {a.CedulaSupervisorNavigation.NombreEmpleado}"
                    //Tipo = a.Actividad
                })
                .ToListAsync();

            return Ok(asignaciones);
        }

        // POST: api/Asignaciones
        [HttpPost]
        public async Task<IActionResult> AsignarOperario([FromBody] JsonElement data)
        {
            try
            {
                string cedulaOperario = data.GetProperty("cedulaOperario").GetString()!;
                string cedulaSupervisor = data.GetProperty("cedulaSupervisor").GetString()!;
                int docEntry = data.GetProperty("docEntry").GetInt32();

                // LEER ACTIVIDAD
                string actividad = "Operación";
                if (data.TryGetProperty("actividad", out JsonElement actProp)) actividad = actProp.GetString() ?? "Operación";

                // LEER FECHA PROGRAMADA (NUEVO)
                DateTime fechaProgramada = DateTime.Now;
                if (data.TryGetProperty("fecha", out JsonElement fechaProp))
                {
                    fechaProgramada = DateTime.Parse(fechaProp.GetString()!);
                }

                var nuevaAsignacion = new Asignacion
                {
                    CedulaOperario = cedulaOperario,
                    CedulaSupervisor = cedulaSupervisor,
                    DocentryOrden = docEntry,
                    EstadoAsignacion = "ACTIVO",
                    FechaAsignacion = fechaProgramada, // Usamos la fecha elegida
                    Actividad = actividad
                };

                _context.Asignacions.Add(nuevaAsignacion);
                await _context.SaveChangesAsync();

                return Ok(new { mensaje = "Programación guardada correctamente" });
            }
            catch (Exception ex)
            {
                return BadRequest($"Error: {ex.Message}");
            }
        }

        [HttpGet("mi-tarea/{cedula}")]
        public async Task<IActionResult> GetMiTareaActiva(string cedula)
        {
            var asignacion = await _context.Asignacions
                .Include(a => a.DocentryOrdenNavigation)
                .Where(a => a.CedulaOperario == cedula && a.EstadoAsignacion == "ACTIVO")
                .OrderByDescending(a => a.FechaAsignacion) // Traerá la última creada
                .FirstOrDefaultAsync();

            if (asignacion == null)
                return NotFound(new { mensaje = "No tienes tareas asignadas hoy." });

            return Ok(new
            {
                idAsignacion = asignacion.IdAsignacion, // <--- ¡AGREGAR ESTO!
                docEntry = asignacion.DocentryOrden,
                numeroOrden = asignacion.DocentryOrdenNavigation.DocnumOrden,
                producto = asignacion.DocentryOrdenNavigation.DescripcionProducto,
                actividad = asignacion.Actividad,
                fechaHora = asignacion.FechaAsignacion
            });
        }

    }
}