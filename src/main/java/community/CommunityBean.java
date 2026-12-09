package community;

import java.sql.Date;

public class CommunityBean {

    private int board_num;
    private int mem_num;
    private String category;
    private Integer est_num;
    private String title;
    private String content;
    private int view_count;
    private int like_count;
    private Date reg_date;
    private String nickname;
    private String board_status;

    public int getBoard_num() {
        return board_num;
    }

    public void setBoard_num(int board_num) {
        this.board_num = board_num;
    }

    public int getMem_num() {
        return mem_num;
    }

    public void setMem_num(int mem_num) {
        this.mem_num = mem_num;
    }

    public String getCategory() {
        return category;
    }

    public void setCategory(String category) {
        this.category = category;
    }

    public Integer getEst_num() {
        return est_num;
    }

    public void setEst_num(Integer est_num) {
        this.est_num = est_num;
    }

    public String getTitle() {
        return title;
    }

    public void setTitle(String title) {
        this.title = title;
    }

    public String getContent() {
        return content;
    }

    public void setContent(String content) {
        this.content = content;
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

    public String getNickname() {
        return nickname;
    }

    public void setNickname(String nickname) {
        this.nickname = nickname;
    }

    public String getBoard_status() {
        return board_status;
    }

    public void setBoard_status(String board_status) {
        this.board_status = board_status;
    }
}
