using System.ComponentModel.DataAnnotations;

namespace MinimarketABC.Models
{
    public class TipoComprobante
    {
        public int TipoComprobanteId { get; set; }

        [Required, StringLength(20)]
        public string Nombre { get; set; } = string.Empty; // Boleta, Factura, Ticket
    }

    public class FormaPago
    {
        public int FormaPagoId { get; set; }

        [Required, StringLength(30)]
        public string Nombre { get; set; } = string.Empty; // Efectivo, Tarjeta, Transferencia
    }
}
