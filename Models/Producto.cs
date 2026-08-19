using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace MinimarketABC.Models
{
    public class Producto
    {
        public int ProductoId { get; set; }

        [Required, StringLength(20)]
        public string Codigo { get; set; } = string.Empty;

        [Required, StringLength(150)]
        public string Descripcion { get; set; } = string.Empty;

        [Column(TypeName = "decimal(10,2)")]
        [Range(0, double.MaxValue, ErrorMessage = "El precio no puede ser negativo")]
        public decimal Precio { get; set; }

        public int MarcaId { get; set; }
        public Marca? Marca { get; set; }

        public bool ManejaLote { get; set; }

        public bool Estado { get; set; } = true;

        public ICollection<Lote>? Lotes { get; set; }
    }
}
