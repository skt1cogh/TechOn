package community;

import java.nio.charset.StandardCharsets;
import java.net.URLEncoder;
import java.util.UUID;

import javax.servlet.http.HttpSession;

public class CommunityUtilDao {

    public static int memberNum(HttpSession session) {

        Object value = session.getAttribute("mem_num");

        return value instanceof Number
            ? ((Number)value).intValue() : 0;
    }


    public static String csrf(HttpSession session) {

        synchronized (session) {

            String token =
                (String)session.getAttribute("community_csrf");

            if (token == null) {

                token = UUID.randomUUID().toString();

                session.setAttribute("community_csrf", token);
            }

            return token;
        }
    }


    public static boolean validToken(HttpSession session, String token) {

        Object expected =
            session.getAttribute("community_csrf");

        return expected != null && expected.equals(token);
    }


    public static int positiveInt(String value) {

        try {

            int num = Integer.parseInt(value);

            return num > 0 ? num : 0;

        } catch (Exception e) {

            return 0;
        }
    }


    public static boolean validText(String value, int maxBytes) {

        return value != null
            && !value.trim().isEmpty()
            && value.getBytes(StandardCharsets.UTF_8).length <= maxBytes;
    }


    public static boolean validCategory(String category) {

        return "free".equals(category)
            || "estimate".equals(category)
            || "assembly".equals(category)
            || "rental".equals(category)
            || "info".equals(category)
            || "question".equals(category)
            || "review".equals(category)
            || "benchmark".equals(category)
            || "notice".equals(category)
            || "inquiry".equals(category)
            || "suggestion".equals(category);
    }


    public static boolean validReason(String reason) {

        return "욕설".equals(reason)
            || "광고 및 홍보".equals(reason)
            || "도배".equals(reason)
            || "허위 정보".equals(reason)
            || "기타".equals(reason);
    }


    public static String html(String value) {

        if (value == null) {

            return "";
        }

        return value.replace("&", "&amp;")
            .replace("<", "&lt;")
            .replace(">", "&gt;")
            .replace("\"", "&quot;")
            .replace("'", "&#39;");
    }


    public static String url(String value) {

        try {

            return URLEncoder.encode(
                value == null ? "" : value, "UTF-8");

        } catch (Exception e) {

            throw new IllegalStateException(e);
        }
    }

}
