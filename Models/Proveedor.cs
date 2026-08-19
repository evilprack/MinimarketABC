using System.ComponentModel.DataAnnotations;

namespace MinimarketABC.Models
{
    public class Proveedor
    {
        public int ProveedorId { get; set; }

        [Required, StringLength(150)]
        public string RazonSocial { get; set; } = string.Empty;

        [Required, StringLength(20)]
        public string NumeroDocumento { get; set; } = string.Empty;

        [StringLength(200)]
        public string? Direccion { get; set; }

        [StringLength(20)]
        public string? Telefono { get; set; }

        [StringLength(100), EmailAddress]
        public string? Correo { get; set; }

        public bool Estado { get; set; } = true;
    }
}
