namespace LICORIX_PROYECT.Helpers;

public static class ImagenHelper
{
    /// Devuelve una URL utilizable para un producto.
    /// Si no hay ImagenURL en BD, devuelve un placeholder coherente con la paleta Noir & Gold.
    public static string Url(string? imagenUrl, string nombre)
    {
        if (!string.IsNullOrWhiteSpace(imagenUrl) &&
            (imagenUrl.StartsWith("http://", StringComparison.OrdinalIgnoreCase) ||
             imagenUrl.StartsWith("https://", StringComparison.OrdinalIgnoreCase) ||
             imagenUrl.StartsWith("/img/", StringComparison.OrdinalIgnoreCase) ||
             imagenUrl.StartsWith("/", StringComparison.OrdinalIgnoreCase)))
        {
            return imagenUrl;
        }
        var texto = Uri.EscapeDataString(string.IsNullOrWhiteSpace(nombre) ? "Licorix" : nombre);
        return $"https://placehold.co/600x800/1c1b1b/fed65b?text={texto}&font=oswald";
    }
}