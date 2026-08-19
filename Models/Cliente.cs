using System.ComponentModel.DataAnnotations;

namespace MinimarketABC.Models
{
    public class Cliente
    {
        public int ClienteId { get; set; }

        [Required, StringLength(20)]
        public string TipoDocumento { get; set; } = "DNI"; // DNI, RUC

        [Required, StringLength(20)]
        public string NumeroDocumento { get; set; } = string.Empty;

        [Required, StringLength(150)]
        public string NombreRazonSocial { get; set; } = string.Empty;

        [StringLength(200)]
        public string? Direccion { get; set; }

        [StringLength(20)]
        public string? Telefono { get; set; }

        public bool Estado { get; set; } = true;
    }
}
