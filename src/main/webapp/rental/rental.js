function priceText(price){
    var str = price + "";
    var result = "";
    for(var i=0; i<str.length; i++){
        if(i!=0 && (str.length-i)%3==0){ result += ","; }
        result += str.substring(i,i+1);
    }
    return result;
}
function clearCost(){
    document.rentalForm.rental_days.value="0일";
    document.rentalForm.daily_price.value="0원";
    document.rentalForm.total_price.value="0원";
    document.rentalForm.expected_cost.value="0";
}
function changeCategory(){
    var category=document.getElementById("categorySelect").value;
    var products=document.getElementById("allProducts");
    var select=document.getElementById("productSelect");
    select.options.length=0;
    select.options[0]=new Option("제품 모델을 선택하세요","");
    for(var i=0;i<products.options.length;i++){
        var option=products.options[i];
        if(option.getAttribute("data-category")==category){
            select.options[select.options.length]=new Option(option.text,option.value);
        }
    }
    select.disabled=(category=="");
    changeProduct();
}
function changeProduct(){
    var products=document.getElementById("allProducts");
    var number=document.getElementById("productSelect").value;
    for(var i=0;i<products.options.length;i++){
        document.getElementById("product_"+products.options[i].value).style.display="none";
    }
    document.getElementById("emptyProduct").style.display=(number=="" ? "block" : "none");
    if(number!=""){ document.getElementById("product_"+number).style.display="block"; }
    calculateCost(false);
}
function calculateCost(showAlert){
    clearCost();
    var fm=document.rentalForm;
    var number=fm.rental_prod_num.value;
    var start=fm.start_date.value;
    var end=fm.end_date.value;
    if(number==""){
        if(showAlert){ alert("대여할 제품을 선택하세요."); }
        return false;
    }
    if(start=="" || end=="" || start.length!=10 || end.length!=10){
        if(showAlert){ alert("시작일과 종료일을 선택하세요."); }
        return false;
    }
    var startDate=new Date(start);
    var endDate=new Date(end);
    var days=(endDate-startDate)/(1000*60*60*24)+1;
    if(isNaN(days) || days<1 || days%1!=0){
        if(showAlert){ alert("종료일은 시작일보다 빠를 수 없습니다."); }
        return false;
    }
    var price=0;
    var products=document.getElementById("allProducts");
    for(var i=0;i<products.options.length;i++){
        if(products.options[i].value==number){ price=parseInt(products.options[i].getAttribute("data-price"),10); }
    }
    var total=price*days;
    if(isNaN(total) || price<1 || total>2147483647){
        if(showAlert){ alert("대여 기간과 요금을 확인해 주세요."); }
        return false;
    }
    fm.rental_days.value=days+"일";
    fm.daily_price.value=priceText(price)+"원";
    fm.total_price.value=priceText(total)+"원";
    fm.expected_cost.value=total;
    return true;
}
function rentalCheck(){
    if(!calculateCost(true)){ return false; }
    return confirm("대여를 신청하시겠습니까?");
}
