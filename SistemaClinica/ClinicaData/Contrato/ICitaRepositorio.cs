using ClinicaEntidades;

namespace ClinicaData.Contrato
{
    public interface ICitaRepositorio
    {
        Task<string> Guardar(Cita objeto);
        Task<string> Cancelar(int Id, int idTenant);
        Task<List<Cita>> ListaCitasPendiente(int IdUsuario, int idTenant);
        Task<List<Cita>> ListaHistorialCitas(int IdUsuario, int idTenant);
        Task<string> CambiarEstado(int IdCita, int IdEstado, string Indicaciones, int idTenant);
    }
}
