using Microsoft.EntityFrameworkCore;
using MinimarketABC.Models;

namespace MinimarketABC.Data
{
    public class ApplicationDbContext : DbContext
    {
        public ApplicationDbContext(DbContextOptions<ApplicationDbContext> options)
            : base(options) { }

        public DbSet<Marca> Marcas => Set<Marca>();
        public DbSet<Producto> Productos => Set<Producto>();
        public DbSet<Proveedor> Proveedores => Set<Proveedor>();
        public DbSet<Lote> Lotes => Set<Lote>();
        public DbSet<Cliente> Clientes => Set<Cliente>();
        public DbSet<Trabajador> Trabajadores => Set<Trabajador>();
        public DbSet<TipoComprobante> TiposComprobante => Set<TipoComprobante>();
        public DbSet<FormaPago> FormasPago => Set<FormaPago>();
        public DbSet<Venta> Ventas => Set<Venta>();
        public DbSet<DetalleVenta> DetalleVentas => Set<DetalleVenta>();

        protected override void OnModelCreating(ModelBuilder modelBuilder)
        {
            base.OnModelCreating(modelBuilder);

            // Mapeo explicito de nombres de tabla (deben coincidir EXACTO con script_bd.sql,
            // que usa nombres en singular: Marca, Producto, Proveedor, Lote, Cliente,
            // Trabajador, TipoComprobante, FormaPago, Venta, DetalleVenta)
            modelBuilder.Entity<Marca>().ToTable("Marca");
            modelBuilder.Entity<Producto>().ToTable("Producto");
            modelBuilder.Entity<Proveedor>().ToTable("Proveedor");
            modelBuilder.Entity<Lote>().ToTable("Lote");
            modelBuilder.Entity<Cliente>().ToTable("Cliente");
            modelBuilder.Entity<Trabajador>().ToTable("Trabajador");
            modelBuilder.Entity<TipoComprobante>().ToTable("TipoComprobante");
            modelBuilder.Entity<FormaPago>().ToTable("FormaPago");
            modelBuilder.Entity<Venta>().ToTable("Venta");
            modelBuilder.Entity<DetalleVenta>().ToTable("DetalleVenta");

            // Indices unicos (reflejan las reglas de negocio del documento)
            modelBuilder.Entity<Marca>()
                .HasIndex(m => m.Nombre).IsUnique();

            modelBuilder.Entity<Producto>()
                .HasIndex(p => p.Codigo).IsUnique();

            modelBuilder.Entity<Proveedor>()
                .HasIndex(p => p.NumeroDocumento).IsUnique();

            modelBuilder.Entity<Cliente>()
                .HasIndex(c => c.NumeroDocumento).IsUnique();

            modelBuilder.Entity<Trabajador>()
                .HasIndex(t => t.Usuario).IsUnique();

            // Un producto pertenece a una marca; una marca tiene varios productos
            modelBuilder.Entity<Producto>()
                .HasOne(p => p.Marca)
                .WithMany(m => m.Productos)
                .HasForeignKey(p => p.MarcaId)
                .OnDelete(DeleteBehavior.Restrict);

            // Venta -> Cliente es opcional (no todas las ventas registran cliente)
            modelBuilder.Entity<Venta>()
                .HasOne(v => v.Cliente)
                .WithMany()
                .HasForeignKey(v => v.ClienteId)
                .OnDelete(DeleteBehavior.Restrict)
                .IsRequired(false);

            modelBuilder.Entity<Venta>()
                .HasOne(v => v.Trabajador)
                .WithMany()
                .HasForeignKey(v => v.TrabajadorId)
                .OnDelete(DeleteBehavior.Restrict);

            modelBuilder.Entity<DetalleVenta>()
                .HasOne(d => d.Venta)
                .WithMany(v => v.Detalles)
                .HasForeignKey(d => d.VentaId)
                .OnDelete(DeleteBehavior.Cascade);

            modelBuilder.Entity<DetalleVenta>()
                .HasOne(d => d.Lote)
                .WithMany()
                .HasForeignKey(d => d.LoteId)
                .OnDelete(DeleteBehavior.Restrict)
                .IsRequired(false);

            // Importe es columna calculada por SQL Server (ver script_bd.sql)
            modelBuilder.Entity<DetalleVenta>()
                .Property(d => d.Importe)
                .HasComputedColumnSql("[Cantidad] * [PrecioVenta]", stored: true);
        }
    }
}
