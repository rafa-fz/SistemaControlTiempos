using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using TempoAPI.Models;
using System.Text.Json;

namespace TempoAPI.Controllers
{
    [Route("api/v1/[controller]")]
    [ApiController]
    public class TiemposController : ControllerBase
    {
        private readonly TempoAPIDbContext _context;

        public TiemposController(TempoAPIDbContext context)
        {
            _context = context;
        }

        // POST: api/v1/Tiempos/operario/toggle
        [HttpPost("operario/toggle")]
        public async Task<IActionResult> ToggleTiempoOperario([FromBody] JsonElement data)
        {
            try
            {
                // CAMBIO: Recibimos el ID exacto de la asignación
                long idAsignacion = data.GetProperty("idAsignacion").GetInt64();

                // 1. Buscar esa asignación específica
                var asignacion = await _context.Asignacions
                    .Include(a => a.TiempoOperarios)
                    .FirstOrDefaultAsync(a => a.IdAsignacion == idAsignacion);

                if (asignacion == null) return BadRequest("Asignación no encontrada.");

                // 2. Buscar cronómetro abierto
                var tiempoAbierto = asignacion.TiempoOperarios.FirstOrDefault(t => t.FinCronometro == null);

                if (tiempoAbierto != null)
                {
                    // STOP
                    tiempoAbierto.FinCronometro = DateTime.Now;
                    TimeSpan duracion = tiempoAbierto.FinCronometro.Value - tiempoAbierto.InicioCronometro;
                    tiempoAbierto.DuracionHora = (decimal)duracion.TotalHours;
                    await _context.SaveChangesAsync();
                    return Ok(new { estado = "DETENIDO", mensaje = "Tiempo detenido." });
                }
                else
                {
                    // START
                    var nuevoTiempo = new TiempoOperario
                    {
                        IdAsignacion = asignacion.IdAsignacion,
                        InicioCronometro = DateTime.Now
                    };
                    _context.TiempoOperarios.Add(nuevoTiempo);
                    await _context.SaveChangesAsync();
                    return Ok(new { estado = "INICIADO", mensaje = "Tiempo iniciado." });
                }
            }
            catch (Exception ex)
            {
                return StatusCode(500, $"Error: {ex.Message}");
            }
        }

        // GET: api/v1/Tiempos/operario/estado/{idAsignacion}
        // CAMBIO: Ahora pedimos estado por ID de asignación, no por cédula
        [HttpGet("operario/estado/{idAsignacion}")]
        public async Task<IActionResult> GetEstadoActual(long idAsignacion)
        {
            var asignacion = await _context.Asignacions
                .Include(a => a.TiempoOperarios)
                .FirstOrDefaultAsync(a => a.IdAsignacion == idAsignacion);

            if (asignacion == null) return Ok(new { corriendo = false });

            var tiempoAbierto = asignacion.TiempoOperarios.FirstOrDefault(t => t.FinCronometro == null);

            if (tiempoAbierto != null)
            {
                var segundos = (int)(DateTime.Now - tiempoAbierto.InicioCronometro).TotalSeconds;
                return Ok(new { corriendo = true, segundosTranscurridos = segundos });
            }

            return Ok(new { corriendo = false, segundosTranscurridos = 0 });
        }
    }
}