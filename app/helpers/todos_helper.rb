module TodosHelper
  def status_completo(boolean)
    boolean ? "🟢​" : "🔴​"
  end

  def date_formater(date)
    formated_date = date.strftime("%d/%m/%Y")
    formated_date
  end
end
