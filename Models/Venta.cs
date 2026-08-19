using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace MinimarketABC.Models
{
    public class Venta
    {
        public int VentaId { get; set; }

        [Required, StringLength(20)]
        public string NumeroComprobante { get; set; } = string.Empty;

        public DateTime Fecha { get; set; } = DateTime.Now;

        // Nullable: las ventas pueden ser para clientes ocasionales (sin ningun tipo de comprobante mas alla de boleta)
        public int? ClienteId { get; set; }
        public Cliente? Cliente { get; set; }

        public int TrabajadorId { get; set; }
        public Trabajador? Trabajador { get; set; }

        public int TipoComprobanteId { get; set; }
        public TipoComprobante? TipoComprobante { get; set; }

        public int FormaPagoId { get; set; }
        public FormaPago? FormaPago { get; set; }

        [Column(TypeName = "decimal(10,2)")]
        public decimal ImporteTotal { get; set; }

        [StringLength(20)]
        public string Estado { get; set; } = "Emitida"; // Emitida, Anulada

        public ICollection<DetalleVenta>? Detalles { get; set; }
    }

    public class DetalleVenta
    {
        public int DetalleVentaId { get; set; }

        public int VentaId { get; set; }
        public Venta? Venta { get; set; }

        public int ProductoId { get; set; }
        public Producto? Producto { get; set; }

        public int? LoteId { get; set; }
        public Lote? Lote { get; set; }

        public int Cantidad { get; set; }

        [Column(TypeName = "decimal(10,2)")]
        public decimal PrecioVenta { get; set; }

        // Columna calculada en la BD (Cantidad * PrecioVenta)
        [DatabaseGenerated(DatabaseGeneratedOption.Computed)]
        [Column(TypeName = "decimal(10,2)")]
        public decimal Importe { get; set; }
    }
}
