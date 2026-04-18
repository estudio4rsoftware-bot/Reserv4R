using ClinicaData.Configuracion;
using ClinicaData.Contrato;
using ClinicaEntidades;
using ClinicaEntidades.DTO;
using Microsoft.Extensions.Options;
using System.Data;
using System.Data.SqlClient;
using System.Xml.Linq;

namespace ClinicaData.Implementacion
{
    public class AgendaPublicaRepositorio : IAgendaPublicaRepositorio
    {
        private readonly ConnectionStrings con;
        public AgendaPublicaRepositorio(IOptions<ConnectionStrings> options)
        {
            con = options.Value;
        }

        public async Task<List<Especialidad>> ListaEspecialidades(int idTenant)
        {
            List<Especialidad> lista = new List<Especialidad>();
            using (var conexion = new SqlConnection(con.CadenaSQL))
            {
                await conexion.OpenAsync();
                SqlCommand cmd = new SqlCommand("sp_agendaPublica_ListaEspecialidad", conexion);
                cmd.Parameters.AddWithValue("@IdTenant", idTenant);
                cmd.CommandType = CommandType.StoredProcedure;
                using (var dr = await cmd.ExecuteReaderAsync())
                {
                    while (await dr.ReadAsync())
                    {
                        lista.Add(new Especialidad()
                        {
                            IdEspecialidad = Convert.ToInt32(dr["IdEspecialidad"]),
                            Nombre = dr["Nombre"].ToString()!
                        });
                    }
                }
            }
            return lista;
        }

        public async Task<List<Doctor>> ListaDoctoresPorEspecialidad(int idEspecialidad, int idTenant)
        {
            List<Doctor> lista = new List<Doctor>();
            using (var conexion = new SqlConnection(con.CadenaSQL))
            {
                await conexion.OpenAsync();
                SqlCommand cmd = new SqlCommand("sp_agendaPublica_ListaDoctor", conexion);
                cmd.Parameters.AddWithValue("@IdEspecialidad", idEspecialidad);
                cmd.Parameters.AddWithValue("@IdTenant", idTenant);
                cmd.CommandType = CommandType.StoredProcedure;
                using (var dr = await cmd.ExecuteReaderAsync())
                {
                    while (await dr.ReadAsync())
                    {
                        lista.Add(new Doctor()
                        {
                            IdDoctor = Convert.ToInt32(dr["IdDoctor"]),
                            Nombres = dr["Nombres"].ToString()!,
                            Apellidos = dr["Apellidos"].ToString()!,
                            Especialidad = new Especialidad() { Nombre = dr["NombreEspecialidad"].ToString()! }
                        });
                    }
                }
            }
            return lista;
        }

        public async Task<List<FechaAtencionDTO>> ListaHorarioDetalle(int idDoctor)
        {
            List<FechaAtencionDTO> lista = new List<FechaAtencionDTO>();
            using (var conexion = new SqlConnection(con.CadenaSQL))
            {
                await conexion.OpenAsync();
                SqlCommand cmd = new SqlCommand("sp_listaDoctorHorarioDetalle", conexion);
                cmd.Parameters.AddWithValue("@IdDoctor", idDoctor);
                cmd.CommandType = CommandType.StoredProcedure;
                using (var dr = await cmd.ExecuteXmlReaderAsync())
                {
                    if (await dr.ReadAsync())
                    {
                        XDocument doc = XDocument.Load(dr);
                        lista = doc.Elements("HorarioDoctor") != null
                            ? (from fa in doc.Element("HorarioDoctor")!.Elements("FechaAtencion")
                               select new FechaAtencionDTO()
                               {
                                   Fecha = fa.Element("Fecha")!.Value,
                                   HorarioDTO = fa.Elements("Horarios") != null
                                       ? (from h in fa.Element("Horarios")!.Elements("Hora")
                                          select new HorarioDTO()
                                          {
                                              IdDoctorHorarioDetalle = Convert.ToInt32(h.Element("IdDoctorHorarioDetalle")!.Value),
                                              Turno = h.Element("Turno")!.Value,
                                              TurnoHora = h.Element("TurnoHora")!.Value
                                          }).ToList()
                                       : new List<HorarioDTO>()
                               }).ToList()
                            : new List<FechaAtencionDTO>();
                    }
                }
            }
            return lista;
        }

        public async Task<Usuario?> BuscarPacientePorCedula(string cedula, int idTenant)
        {
            Usuario? objeto = null;
            using (var conexion = new SqlConnection(con.CadenaSQL))
            {
                await conexion.OpenAsync();
                SqlCommand cmd = new SqlCommand("sp_agendaPublica_BuscarPaciente", conexion);
                cmd.Parameters.AddWithValue("@Cedula", cedula);
                cmd.Parameters.AddWithValue("@IdTenant", idTenant);
                cmd.CommandType = CommandType.StoredProcedure;
                using (var dr = await cmd.ExecuteReaderAsync())
                {
                    if (await dr.ReadAsync())
                    {
                        objeto = new Usuario()
                        {
                            IdUsuario = Convert.ToInt32(dr["IdUsuario"]),
                            NumeroDocumentoIdentidad = dr["NumeroDocumentoIdentidad"].ToString()!,
                            Nombre = dr["Nombre"].ToString()!,
                            Apellido = dr["Apellido"].ToString()!,
                            Correo = dr["Correo"].ToString()!
                        };
                    }
                }
            }
            return objeto;
        }

        public async Task<(int IdUsuario, string MsgError)> CrearObtenerPaciente(
            string cedula, string nombre, string apellido, string correo, int idTenant)
        {
            int idUsuario = 0;
            string msgError = "";
            using (var conexion = new SqlConnection(con.CadenaSQL))
            {
                await conexion.OpenAsync();
                SqlCommand cmd = new SqlCommand("sp_agendaPublica_CrearPaciente", conexion);
                cmd.Parameters.AddWithValue("@Cedula", cedula);
                cmd.Parameters.AddWithValue("@Nombre", nombre);
                cmd.Parameters.AddWithValue("@Apellido", apellido);
                cmd.Parameters.AddWithValue("@Correo", correo);
                cmd.Parameters.AddWithValue("@IdTenant", idTenant);
                cmd.Parameters.Add("@IdUsuario", SqlDbType.Int).Direction = ParameterDirection.Output;
                cmd.Parameters.Add("@MsgError", SqlDbType.VarChar, 100).Direction = ParameterDirection.Output;
                cmd.CommandType = CommandType.StoredProcedure;
                try
                {
                    await cmd.ExecuteNonQueryAsync();
                    idUsuario = Convert.ToInt32(cmd.Parameters["@IdUsuario"].Value);
                    msgError = Convert.ToString(cmd.Parameters["@MsgError"].Value)!;
                }
                catch { msgError = "Error al registrar paciente"; }
            }
            return (idUsuario, msgError);
        }

        public async Task<string> GuardarCita(Cita cita)
        {
            string respuesta = "";
            using (var conexion = new SqlConnection(con.CadenaSQL))
            {
                await conexion.OpenAsync();
                SqlCommand cmd = new SqlCommand("sp_guardarCita", conexion);
                cmd.Parameters.AddWithValue("@IdUsuario", cita.Usuario.IdUsuario);
                cmd.Parameters.AddWithValue("@IdDoctorHorarioDetalle", cita.DoctorHorarioDetalle.IdDoctorHorarioDetalle);
                cmd.Parameters.AddWithValue("@IdEstadoCita", cita.EstadoCita.IdEstadoCita);
                cmd.Parameters.AddWithValue("@FechaCita", cita.FechaCita);
                cmd.Parameters.AddWithValue("@IdTenant", cita.IdTenant);
                cmd.Parameters.Add("@msgError", SqlDbType.VarChar, 100).Direction = ParameterDirection.Output;
                cmd.CommandType = CommandType.StoredProcedure;
                try
                {
                    await cmd.ExecuteNonQueryAsync();
                    respuesta = Convert.ToString(cmd.Parameters["@msgError"].Value)!;
                }
                catch { respuesta = "Error al guardar la cita"; }
            }
            return respuesta;
        }
    }
}
