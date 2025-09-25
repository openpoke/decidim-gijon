# frozen_string_literal: true

class GijonSoap
  def initialize(action, body)
    @action = action
    @body = body
  end

  def self.login
    string = <<~XML
      <gen:user>#{ENV.fetch("GIJON_SOAP_USER", nil)}</gen:user>
      <gen:password>#{ENV.fetch("GIJON_SOAP_PASSWORD", nil)}</gen:password>
    XML
    new("login", string)
  end

  def self.dni(dni)
    token = login.token
    data = <<~XML
      <PoblacionServices xmlns="http://dto.poblacion.conecta.es" xmlns:ns2="http://dto.commons.conecta.es">
      <getListHabitanteByDNI>
      <getListHabitanteByDNIRequest>
        <ODPARINS>5600200000000000205016</ODPARINS>
        <TIPODOC>1</TIPODOC>
      <IDNUMBER>#{dni}</IDNUMBER>
      <NIVEL>1</NIVEL>
      </getListHabitanteByDNIRequest>
      </getListHabitanteByDNI>
      </PoblacionServices>
    XML
    data_encoded = CGI.escapeHTML(data).gsub("\n", "")
    string = <<~XML
      <gen:xmlIn><![CDATA[<taoServiceRequest>
      <application>EPOB</application>
      <businessName>ConectaVolanteePobBC</businessName>
      <operationName>getListHabitanteByDNI</operationName>
      <data>#{data_encoded}</data>
      <type>JAXB</type>
      <idSender>STA</idSender>
      </taoServiceRequest>]]></gen:xmlIn>
      <gen:token>#{token}</gen:token>
    XML
    new("doOperationTAO", string)
  end
  attr_accessor :action, :body

  def response
    return @response if defined?(@response)

    begin
      response ||= Faraday.new.post ENV.fetch("GIJON_SOAP_URL", nil) do |request|
        request.headers["Content-Type"] = "text/xml;charset=UTF-8'"
        request.headers["SOAPAction"] = "add"
        request.body = request_body
      end
    rescue Faraday::Error => e
      Rails.logger.error "SOAP CONNECTION ERROR: #{e.message}"
      throw e
    end
    @response ||= Nokogiri::XML(response.body).remove_namespaces!
  end

  def slim_response
    response.search("Body").children
  end

  def request_body
    @request_body ||= <<~XML
      <soapenv:Envelope xmlns:soapenv="http://schemas.xmlsoap.org/soap/envelope/" xmlns:gen="http://generic.services.conecta.es" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance">
        <soapenv:Header/>
        <soapenv:Body>
          <gen:#{action}>
            #{body}
          </gen:#{action}>
        </soapenv:Body>
      </soapenv:Envelope>
    XML
  end

  def token
    @token ||= begin
      login_response = Nokogiri::XML(slim_response.search("loginResponse").to_s)
      login_response.remove_namespaces!
      login_response.search("loginReturn").text
    end
  end

  def tao_return
    @tao_return ||= begin
      tao_response = Nokogiri::XML(slim_response.search("doOperationTAOResponse").to_s)
      tao_response.remove_namespaces!
      tao_response.search("doOperationTAOReturn").text
    end
  end

  def data_response
    @data_response ||= begin
      tao_response = Nokogiri::XML(tao_return)
      sub_xml = Nokogiri.XML(tao_response.text.strip).remove_namespaces!
      sub_xml.search("getListHabitanteByDNIResponse")
    end
  end
end
