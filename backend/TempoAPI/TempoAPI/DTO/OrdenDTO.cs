namespace TempoAPI.DTOs
{
    public class OrdenDTO
    {
        public int DocentryOrden { get; set; }          // DocEntry (Clave interna)
        public string NumeroOrden { get; set; } = null!; // DocNum (Visible)
        public string CodigoProducto { get; set; } = null!;
        public string Producto { get; set; } = null!;
        public decimal Cantidad { get; set; }
        public string Estado { get; set; } = null!;
        public string Lote { get; set; } = null;
        public string Almacen { get; set; } = null;
        public DateTime FechaCreacion { get; set; }
        public int OperariosAsignados { get; set; } // Un contador útil
    }
}