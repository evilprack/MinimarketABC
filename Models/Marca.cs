using System.ComponentModel.DataAnnotations;

namespace MinimarketABC.Models
{
    public class Marca
    {
        public int MarcaId { get; set; }

        [Required(ErrorMessage = "El nombre de la marca es obligatorio")]
        [StringLength(100)]
        public string Nombre { get; set; } = string.Empty;

        public bool Estado { get; set; } = true;

        public ICollection<Producto>? Productos { get; set; }
    }
}
