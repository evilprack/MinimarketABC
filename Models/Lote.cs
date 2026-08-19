using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace MinimarketABC.Models
{
    public class Lote
    {
        public int LoteId { get; set; }

        [Required, StringLength(30)]
        public string CodigoLote { get; set; } = string.Empty;

        public int ProductoId { get; set; }
        public Producto? Producto { get; set; }

        public int ProveedorId { get; set; }
        public Proveedor? Proveedor { get; set; }

        [DataType(DataType.Date)]
        public DateTime FechaIngreso { get; set; } = DateTime.Today;

        [DataType(DataType.Date)]
        public DateTime? FechaVencimiento { get; set; }

        public int CantidadIngresada { get; set; }
        public int CantidadDisponible { get; set; }

        [Column(TypeName = "decimal(10,2)")]
        public decimal PrecioCompra { get; set; }

        public bool Estado { get; set; } = true;
    }
}
