using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using TempoAPI.DTO;
using TempoAPI.Models;
using TempoAPI.Utilities;

namespace TempoAPI.Controllers
{
    [Route("api/v1/[controller]")]
    [ApiController]
    public class AuthController : ControllerBase
    {
        private readonly TempoAPIDbContext _context;

        public AuthController(TempoAPIDbContext context)
        {
            _context = context;
        }

        // POST: api/v1/Auth/login
        [HttpPost("login")]
        public async Task<IActionResult> Login([FromBody] LoginDTO login)
        {
            // 1. Validar que venga la cédula
            if (string.IsNullOrEmpty(login.Cedula))
            {
                return BadRequest(new { mensaje = "La cédula es obligatoria." });
            }

            // 2. BUSCAR EMPLEADO (Para saber quién es y qué rol tiene)
            var empleado = await _context.Empleados
                .Include(e => e.IdRolNavigation)
                .FirstOrDefaultAsync(x => x.CedulaEmpleado == login.Cedula);

            // Validaciones básicas de existencia
            if (empleado == null) return Unauthorized(new { mensaje = "Cédula no registrada." });
            if (empleado.Estado == false) return Unauthorized(new { mensaje = "Usuario inactivo." });

            // 3. OBTENER ROL
            string nombreRol = empleado.IdRolNavigation?.NombreRol ?? "SIN_ROL";

            // Normalizamos a mayúsculas para comparar seguro
            // OJO: Asegúrate que tu rol en BD contenga la palabra "OPERARIO" (ej: "Operario", "OPERARIO DE PROD", etc.)
            bool esOperario = nombreRol.ToUpper().Contains("OPERARIO");

            // 4. LÓGICA DE SEGURIDAD (El filtro que necesitas)
            if (esOperario)
            {
                // === CASO 1: ES OPERARIO ===
                // Pasa directo. No validamos contraseña.
                // (A menos que quieras validar algo más, aquí entra directo)
            }
            else
            {
                // === CASO 2: NO ES OPERARIO (Supervisor, Admin, etc.) ===

                // A. ¿Viene vacía la contraseña? (Caso Tablet) -> BLOQUEAR
                if (string.IsNullOrEmpty(login.Contrasena))
                {
                    return Unauthorized(new { mensaje = "Acceso restringido. Los supervisores deben usar su contraseña." });
                }

                // B. ¿Trae contraseña? -> VALIDARLA EN BASE DE DATOS
                string passHash = Encriptador.ConvertirSHA256(login.Contrasena);

                var auth = await _context.Autenticacions
                    .FirstOrDefaultAsync(a => a.CedulaEmpleado == login.Cedula && a.ContrasenaHash == passHash);

                if (auth == null) return Unauthorized(new { mensaje = "Contraseña incorrecta." });
                if (auth.Estado == false) return Unauthorized(new { mensaje = "Cuenta bloqueada." });
            }

            // 5. RESPUESTA EXITOSA (Si pasó las validaciones de arriba)
            return Ok(new
            {
                mensaje = "Bienvenido al sistema TEMPO",
                cedula = empleado.CedulaEmpleado,
                nombre = empleado.NombreEmpleado,
                cargo = empleado.CargoEmpleado,
                area = empleado.AreaEmpleado,
                rol = nombreRol.ToLower().Trim() // Retorna "operario", "supervisor", etc.
            });
        }

        // POST: api/Auth/registro-prueba
        // (Endpoint temporal para que puedas crear tu primer usuario desde Swagger)
        [HttpPost("registro-prueba")]
        public async Task<IActionResult> RegistroPrueba([FromBody] LoginDTO login)
        {
            // Validar si ya existe
            if (await _context.Empleados.AnyAsync(e => e.CedulaEmpleado == login.Cedula))
            {
                return BadRequest("Esa cédula ya está registrada");
            }

            // 1. Crear Empleado
            var nuevoEmpleado = new Empleado
            {
                CedulaEmpleado = login.Cedula,
                NombreEmpleado = "Usuario Prueba",
                CargoEmpleado = "Tester",
                AreaEmpleado = "PRODUCCION",
                //FechaRegistro = DateTime.Now,
                Estado = true
            };

            // 2. Crear Autenticacion
            var nuevaAuth = new Autenticacion
            {
                CedulaEmpleado = login.Cedula,
                ContrasenaHash = Encriptador.ConvertirSHA256(login.Contrasena),
                FechaCreacionContrasena = DateTime.Now,
                Estado = true
            };

            //// 3. Asignar Rol (Por defecto SUPERVISOR para que puedas probar todo)
            //var nuevoRol = new Rol
            //{
            //    CedulaEmpleado = login.Cedula,
            //    NombreRol = "SUPERVISOR"
            //};

            try
            {
                _context.Empleados.Add(nuevoEmpleado);
                _context.Autenticacions.Add(nuevaAuth);
                //_context.Rols.Add(nuevoRol);

                await _context.SaveChangesAsync();
                return Ok($"Usuario {login.Cedula} creado con éxito. Rol: SUPERVISOR");
            }
            catch (Exception ex)
            {
                return StatusCode(500, $"Error al crear usuario: {ex.Message}");
            }
        }
    }
}