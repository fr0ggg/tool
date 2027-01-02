-- FAX (stella S, shoot): il foglio che parte e trova da solo il destinatario resta. Al primo colpo e poi
-- ogni sei accanto a te spunta un vecchio fax e un altro atterra vicino al nemico, uniti da un filo del
-- telefono tutto a riccioli. Una gobbetta corre lungo il filo, "BIIIP... GRIII... KSSSH!", e il fax laggiu'
-- stampa un foglio lunghissimo che scivola per terra sotto il nemico (il cerchio e' l'avviso). "PAGINA 1
-- DI 1!"... ma la carta del fax si arriccia sempre: il foglio si ARROTOLA da solo dalla punta, il rotolo
-- cresce e travolge il nemico, poi salta in aria: "RICEVUTO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BEIGE = Color3.fromRGB(225, 215, 185)
	local GREY = Color3.fromRGB(120, 120, 130)
	local PAPER = Color3.fromRGB(250, 250, 240)
	local CORD = 8
	local SHEET = 11

	local function machine(at, face, cB, cG, L)
		local cf = CFrame.lookAt(at + UP * 1, at + UP * 1 + face)
		local box = S.part({ size = Vector3.new(3.4, 2, 3), color = cB, life = L, cf = cf })
		local slot = S.part({ size = Vector3.new(2.6, 0.3, 0.6), color = cG, life = L, cf = cf * CFrame.new(0, 0.6, -1.4) })
		return box, slot
	end

	local function send(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local cB = item.colors[1] or BEIGE
		local cG = item.colors[2] or GREY
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 120, 80))
		local L = 3
		local O = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local sd = d:Cross(UP).Unit
		local F1 = O + sd * 3.5
		local F2 = P + sd * 5
		local box1 = machine(F1, d, cB, cG, L)
		local box2 = machine(F2, -sd, cB, cG, L)
		S.fx("thud", { pos = F2, r = 3 })
		-- filo a riccioli tra i due fax
		local A, B = F1 + UP * 2.2, F2 + UP * 2.2
		local function cordAt(x)
			local p = A:Lerp(B, x)
			return p + UP * (math.sin(x * math.pi) * 3 + math.sin(x * math.pi * 10) * 0.5)
		end
		for i = 1, CORD do
			local a, b = cordAt((i - 1) / CORD), cordAt(i / CORD)
			S.part({ size = Vector3.new(0.25, 0.25, (b - a).Magnitude), color = Color3.fromRGB(40, 40, 45), life = L - 0.4, cf = CFrame.lookAt((a + b) / 2, b) })
		end
		local bump = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = c, neon = true, life = 0.8 })
		S.anim(0.6, function(a)
			bump.CFrame = CFrame.new(cordAt(a))
		end, function()
			S.remove(bump)
		end)
		S.say(box1, "BIIIP...", cG, 0.4)
		G.after(0.3, function()
			S.say(A:Lerp(B, 0.5) + UP * 5, "GRIII... KSSSH!", cG, 0.5)
		end, "fax grii")
		-- il foglio esce dal fax e scivola sotto il nemico; x = quanto e' lungo, roll = dove si arrotola
		local sheet = S.part({ size = Vector3.new(4, 0.08, 0.1), color = PAPER, life = L, transp = 1 })
		local roll = S.part({ shape = "Cylinder", size = Vector3.new(4.2, 1, 1), color = PAPER, life = L, transp = 1 })
		local S0 = F2 - sd * 1.6 + UP * 0.1
		local st = { len = 0, r = 0.6, start = 0 }
		local function draw()
			local a = S0 - sd * st.start
			local b = S0 - sd * st.len
			local l = math.max(0.1, st.len - st.start)
			sheet.Size = Vector3.new(4, 0.08, l)
			sheet.CFrame = CFrame.lookAt((a + b) / 2, b)
		end
		G.after(0.6, function()
			S.say(box2, "BIIIP!", c, 0.4)
			sheet.Transparency = 0
			S.anim(0.5, function(a)
				st.len = SHEET * a
				draw()
			end)
		end, "fax stampa")
		G.after(0.7, function()
			S.warn(P, 3, 1.3, c)
		end, "fax avviso")
		G.after(1.15, function()
			S.say(P + UP * 6, "PAGINA 1 DI 1!", cG, 0.6)
		end, "fax pagina")
		G.after(1.35, function()
			if not u.alive then
				return
			end
			roll.Transparency = 0
			local seen = {}
			local last = S0 - sd * SHEET
			S.anim(0.8, function(a)
				st.len = SHEET * (1 - a)
				st.r = 0.6 + 1.8 * a
				draw()
				local p = S0 - sd * st.len + UP * (st.r / 2)
				roll.Size = Vector3.new(4.2, st.r, st.r)
				roll.CFrame = CFrame.lookAt(p, p + d) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(a * 14, 0, 0)
				if u.alive then
					S.sweep(u, last, p, 2, 7 * k, { knock = 18, up = 6, fx = item.fx, bag = w }, seen)
				end
				last = p
			end, function()
				S.remove(sheet)
				S.show("label", P + UP * 5, { tx = "ARROTOLATO!", c = PAPER, size = 1 })
				local p0 = roll.Position
				S.fly(roll, p0, p0 + UP * 6 - sd * 2, 0.4, 0, function()
					S.say(roll, "RICEVUTO!", c, 0.6)
				end)
			end)
		end, "fax arrotola")
		G.after(2.5, function()
			S.fade(box1, 0.3)
			S.fade(box2, 0.3)
			S.fade(roll, 0.4)
		end, "fax fine")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 6 ~= 1 or G.now() - (w.faxT or -10) < 3.2 then
				return
			end
			w.faxT = G.now()
			G.after(0.1, function()
				send(ps, item, w)
			end, "fax")
		end,
	}
end
