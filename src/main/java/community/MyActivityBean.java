package community;

import java.sql.Date;

public class MyActivityBean {

    private int num;
    private int board_num;
    private String category;
    private String title;
    private String nickname;
    private String content;
    private String reason;
    private String status;
    private String board_status;
    private int view_count;
    private int like_count;
    private Date reg_date;

    public int getNum() {
        return num;
    }

    public void setNum(int num) {
        this.num = num;
    }

    public int getBoard_num() {
        return board_num;
    }

    public void setBoard_num(int board_num) {
        this.board_num = board_num;
    }

    public String getCategory() {
        return category;
    }

    public void setCategory(String category) {
        this.category = category;
    }

    public String getTitle() {
        return title;
    }

    public void setTitle(String title) {
        this.title = title;
    }

    public String getNickname() {
        return nickname;
    }

    public void setNickname(String nickname) {
        this.nickname = nickname;
    }

    public String getContent() {
        return content;
    }

    public void setContent(String content) {
        this.content = content;
    }

    public String getReason() {
        return reason;
    }

    public void setReason(String reason) {
        this.reason = reason;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public String getBoard_status() {
        return board_status;
    }

    public void setBoard_status(String board_status) {
        this.board_status = board_status;
    }

    public int getView_count() {
        return view_count;
    }

    public void setView_count(int view_count) {
        this.view_count = view_count;
    }

    public int getLike_count() {
        return like_count;
    }

    public void setLike_count(int like_count) {
        this.like_count = like_count;
    }

    public Date getReg_date() {
        return reg_date;
    }

    public void setReg_date(Date reg_date) {
        this.reg_date = reg_date;
    }

    public String getCategoryName() {
        if (category == null) return "";
        switch (category) {
            case "free": return "자유";
            case "estimate": return "견적";
            case "assembly": return "조립";
            case "rental": return "대여";
            case "info": return "정보";
            case "question": return "질문";
            case "review": return "리뷰";
            case "benchmark": return "벤치마크";
            case "notice": return "공지사항";
            case "inquiry": return "문의사항";
            case "suggestion": return "요구 게시판";
            default: return category;
        }
    }
}
