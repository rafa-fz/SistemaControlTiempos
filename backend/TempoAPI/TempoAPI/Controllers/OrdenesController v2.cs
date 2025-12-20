//using Microsoft.AspNetCore.Mvc;
//using Microsoft.EntityFrameworkCore;
//using TempoAPI.Models;

//namespace TempoAPI.Controllers
//{
//    [Route("api/v1/[controller]")]
//    [ApiController]
//    public class OrdenesController : ControllerBase
//    {
//        private readonly TempoAPIDbContext _context;

//        public OrdenesController(TempoAPIDbContext context)
//        {
//            _context = context;
//        }

//        // GET: api/v1/Ordenes/calendario?mes=12&anio=2025
//        [HttpGet("calendario")]
//        public async Task<ActionResult<IEnumerable<dynamic>>> GetOrdenesCalendario(int mes, int anio)
//        {
//            if (mes < 1 || mes > 12) return BadRequest("Mes inválido");

//            var ordenes = await _context.Ordens
//                // 1. Filtro de Fecha (Mes y Año)
//                .Where(o => o.FechaCreacion.Year == anio && o.FechaCreacion.Month == mes)

//                // 2. NUEVO FILTRO: Solo órdenes que tengan personal asignado
//                // Esto verifica que la tabla relacionada 'Asignacion' tenga al menos un registro para esta orden.
//                .Where(o => o.Asignacions.Any())

//                .Select(o => new
//                {
//                    id = o.DocentryOrden.ToString(),
//                    titulo = $"Orden #{o.DocnumOrden} - {o.DescripcionProducto}",
//                    fecha = o.FechaCreacion,
//                    estado = o.EstadoOrden,
//                    // Opcional: Podrías mandar cuántos operarios hay
//                    // cantidad_asignada = o.Asignacions.Count(), 
//                    tipo = "Producción"
//                })
//                .ToListAsync();

//            return Ok(ordenes);
//        }
//    }
//}