using LICORIX_PROYECT.Models;

namespace LICORIX_PROYECT.Data.Interfaces;

public interface IUsuarioRepositorio
{
    List<Usuario> Listar();
    Usuario? ObtenerPorId(int id);
    Usuario? ValidarLogin(string correo, string contrasena);
    bool ExisteCorreo(string correo);
    void Insertar(Usuario usuario);
    void Actualizar(Usuario usuario);
    void Eliminar(int id);
}