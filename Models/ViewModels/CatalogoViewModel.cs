namespace LICORIX_PROYECT.Models.ViewModels;

public class CatalogoViewModel
{
    public List<Producto> Productos { get; set; } = new();
    public List<Categoria> Categorias { get; set; } = new();
    public int? IdCategoriaSeleccionada { get; set; }
    public string? TextoBusqueda { get; set; }
    public string Orden { get; set; } = "nombre";   // nombre, precio-asc, precio-desc
    public decimal? PrecioMin { get; set; }
    public decimal? PrecioMax { get; set; }
}