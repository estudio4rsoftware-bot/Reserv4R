using ClinicaEntidades;
using ClinicaEntidades.DTO;

namespace ClinicaData.Contrato
{
    public interface IAgendaPublicaRepositorio
    {
        Task<List<Especialidad>> ListaEspecialidades(int idTenant);
        Task<List<Doctor>> ListaDoctoresPorEspecialidad(int idEspecialidad, int idTenant);
        Task<List<FechaAtencionDTO>> ListaHorarioDetalle(int idDoctor);
        Task<Usuario?> BuscarPacientePorCedula(string cedula, int idTenant);
        Task<(int IdUsuario, string MsgError)> CrearObtenerPaciente(string cedula, string nombre, string apellido, string correo, int idTenant);
        Task<string> GuardarCita(Cita cita);
    }
}
