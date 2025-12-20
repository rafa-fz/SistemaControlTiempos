using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using TempoAPI.Models;
using TempoAPI.DTOs;
using System.Text.Json;

namespace TempoAPI.Controllers
{
    [Route("api/v1/[controller]")] // CAMBIO: Agregado v1
    [ApiController]
    public class RecursosController : ControllerBase
    {
        private readonly TempoAPIDbContext _context;

        public RecursosController(TempoAPIDbContext context)
        {
            _context = context;
        }

        // GET: api/v1/Recursos/por-orden/{docEntry}
        [HttpGet("por-orden/{docEntry}")]
        public async Task<ActionResult<IEnumerable<RecursoDTO>>> GetRecursosPorOrden(int docEntry)
        {
            var recursos = await _context.Recursos
                .Where(r => r.DocentryOrden == docEntry)
                .Select(r => new RecursoDTO
                {
                    Codigo = r.CodigoRecurso, // Ahora ambos son string
                    Nombre = r.DescripcionRecurso ?? "Sin Nombre",
                    Unidad = r.UnidadMedida ?? "Unid",
                    // Verificamos si está activo (buscando en TiempoMaquina)
                    EstaActivo = r.TiempoMaquinas.Any(t => t.FinMaquina == null)
                })
                .ToListAsync();

            return Ok(recursos);
        }

        // POST: api/v1/Recursos/registrar-tiempo
        [HttpPost("registrar-tiempo")]
        public async Task<IActionResult> RegistrarTiempo([FromBody] JsonElement data)
        {
            try
            {
                string codigoRecurso = data.GetProperty("codigo").GetString()!; // Leemos como string

                // 1. Buscar el recurso (usando Include para ver sus tiempos)
                var recurso = await _context.Recursos
                    .Include(r => r.TiempoMaquinas)
                    .FirstOrDefaultAsync(r => r.CodigoRecurso == codigoRecurso);

                if (recurso == null) return NotFound("Máquina no encontrada.");

                // 2. Buscar tiempo activo
                var tiempoActivo = recurso.TiempoMaquinas.FirstOrDefault(t => t.FinMaquina == null);

                if (tiempoActivo != null)
                {
                    // STOP
                    tiempoActivo.FinMaquina = DateTime.Now;
                    await _context.SaveChangesAsync();
                    return Ok(new { estado = "DETENIDO", mensaje = "Máquina detenida." });
                }
                else
                {
                    // START
                    var nuevoTiempo = new TiempoMaquina
                    {
                        CodigoRecurso = recurso.CodigoRecurso, // Usamos la FK correcta
                        DocentryOrden = recurso.DocentryOrden, // Necesario por la llave compuesta
                        InicioMaquina = DateTime.Now
                    };
                    _context.TiempoMaquinas.Add(nuevoTiempo);
                    await _context.SaveChangesAsync();
                    return Ok(new { estado = "INICIADO", mensaje = "Máquina iniciada." });
                }
            }
            catch (Exception ex)
            {
                return BadRequest($"Error: {ex.Message}");
            }
        }

        // POST: api/v1/Recursos/crear-demo/{docEntry}
        [HttpPost("crear-demo/{docEntry}")]
        public async Task<IActionResult> CrearRecursosDemo(int docEntry)
        {
            if (await _context.Recursos.AnyAsync(r => r.DocentryOrden == docEntry))
                return Ok("Ya existen recursos.");

            var recursos = new List<Recurso>
            {
                new Recurso { DocentryOrden = docEntry, CodigoRecurso = "MAQ-MZ-" + docEntry, DescripcionRecurso = "MEZCLADORA", UnidadMedida = "HORAS" },
                new Recurso { DocentryOrden = docEntry, CodigoRecurso = "MAQ-ENV-" + docEntry, DescripcionRecurso = "ENVASADORA", UnidadMedida = "HORAS" }
            };

            _context.Recursos.AddRange(recursos);
            await _context.SaveChangesAsync();
            return Ok("Recursos creados.");
        }
    }
}