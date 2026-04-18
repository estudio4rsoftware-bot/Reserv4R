using ClinicaEntidades;

namespace ClinicaData.Contrato
{
    public interface IUsuarioRepositorio
    {
        Task<List<Usuario>> Lista(int idTenant, int IdRolUsuario = 0);
        Task<Usuario> Login(string DocumentoIdentidad, string Clave);
        Task<string> Guardar(Usuario objeto);
        Task<string> Editar(Usuario objeto);
        Task<int> Eliminar(int Id, int idTenant);
    }
}
