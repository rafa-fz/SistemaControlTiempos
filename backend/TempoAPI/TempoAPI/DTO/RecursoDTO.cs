namespace TempoAPI.DTOs
{
    public class RecursoDTO
    {
        public string Codigo { get; set; } = null!; // CAMBIO: string para seguridad
        public string Nombre { get; set; } = null!;
        public string Unidad { get; set; } = null!;
        public bool EstaActivo { get; set; }
    }
}