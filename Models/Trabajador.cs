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

        // Se guarda con PasswordHasher<Trabajador> de ASP.NET Core, nunca en texto plano
        [Required]
        public string PasswordHash { get; set; } = string.Empty;

        [Required, StringLength(30)]
        public string Rol { get; set; } = "Vendedor"; // Administrador, Vendedor

        public bool Estado { get; set; } = true;
    }
}
