using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using TempoAPI.Models;
using TempoAPI.DTOs;

namespace TempoAPI.Controllers
{
    [Route("api/v1/[controller]")]
    [ApiController]
    public class OrdenesController : ControllerBase
    {
        private readonly TempoAPIDbContext _context;

        public OrdenesController(TempoAPIDbContext context)
        {
            _context = context;
        }

        // GET: api/Ordenes
        [HttpGet]
        public async Task<ActionResult<IEnumerable<OrdenDTO>>> GetOrdenes()
        {
            var ordenes = await _context.Ordens
                .Where(o => o.EstadoOrden != "CANCELADA")
                .OrderByDescending(o => o.FechaCreacion)
                .Select(o => new OrdenDTO
                {
                    DocentryOrden = o.DocentryOrden,
                    NumeroOrden = o.DocnumOrden,
                    CodigoProducto = o.CodigoProducto,
                    Producto = o.DescripcionProducto,
                    Cantidad = o.CantidadPlanificada,
                    Estado = o.EstadoOrden,
                    Lote = o.LoteProducto,
                    Almacen = o.AlmacenProducto,

                    OperariosAsignados = _context.Asignacions.Count(a => a.DocentryOrden == o.DocentryOrden && a.EstadoAsignacion == "ACTIVO")
                })
                .ToListAsync();

            return Ok(ordenes);
        }
    }
}