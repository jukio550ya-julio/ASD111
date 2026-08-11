using LICORIX_PROYECT.Models;

namespace LICORIX_PROYECT.Data.Interfaces;

public interface IPromocionRepositorio
{
    List<Promocion> Listar();
    Promocion? ObtenerPorId(int id);
    void Insertar(Promocion promocion);
    void Actualizar(Promocion promocion);
    void Eliminar(int id);
}