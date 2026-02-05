<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ page import="java.net.*,java.io.*" %>
        <!DOCTYPE html>
        <html>

        <head>
            <title>API Test</title>
        </head>

        <body>
            <h1>Server-Side API Test</h1>
            <% try { String
                u="https://api-goats.plaync.com/lms/v2.0/price/search/item?searchKeyword=%EB%A7%88%EC%A1%B1%EC%9D%98+%EA%B2%80&locale=ko-KR&size=50&sale=true&page=1"
                ; URL url=new URL(u); HttpURLConnection c=(HttpURLConnection) url.openConnection();
                c.setRequestMethod("GET"); c.setRequestProperty("User-Agent", "Mozilla/5.0" );
                c.setRequestProperty("Referer", "https://lineagem.plaync.com/" ); int code=c.getResponseCode();
                out.println("Response: " + code + " <br>");

                InputStream is = (code >= 400) ? c.getErrorStream() : c.getInputStream();
                if (is != null) {
                BufferedReader br = new BufferedReader(new InputStreamReader(is, "UTF-8"));
                String line;
                out.println("<textarea style='width:100%; height:300px;'>");
        while ((line = br.readLine()) != null) {
            out.println(line);
        }
        out.println("</textarea>");
                } else {
                out.println("Stream is null");
                }
                } catch (Exception e) {
                out.println("Error: " + e.getMessage());
                }
                %>
        </body>

        </html>