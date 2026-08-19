using System.ComponentModel.DataAnnotations;

namespace MinimarketABC.Models
{
    public class Trabajador
    {
        public int TrabajadorId { get; set; }

        [Required, StringLength(100)]
        public string Nombres { get; set; } = string.Empty;

        [Required, StringLength(100)]
        public string Apellidos { get; set; } = string.Empty;

        [Required, StringLength(20)]
        public string NumeroDocumento { get; set; } = string.Empty;

        [Required, StringLength(50)]
        public string Usuario { get; set; } = string.Empty;

        // Hash pa la contra, no es textito plano
        [Required]
        public string PasswordHash { get; set; } = string.Empty;

        [Required, StringLength(30)]
        public string Rol { get; set; } = "Vendedor"; // Administrador, Vendedor

        public bool Estado { get; set; } = true;
    }
}
