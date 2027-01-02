-- PORTAMINE (stella K, shoot): le raffiche di mine sottili restano. Al primo colpo e poi ogni quattro
-- sopra il nemico appare un portamine gigante a punta in giu': "CLIC! CLIC! CLIC!", a ogni clic la mina
-- esce un pezzo di piu' e scende verso di lui (il cerchio e' l'avviso). Arriva, preme, preme... "CRAC!":
-- la mina si spezza sulla sua testa e i pezzetti schizzano via in quattro direzioni, dove si accendono
-- quattro cerchietti: chi ci sta sotto si becca le schegge.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BODY = Color3.fromRGB(50, 90, 200)
	local STEEL = Color3.fromRGB(200, 205, 215)
	local LEAD = Color3.fromRGB(45, 45, 50)
	local VERT = CFrame.Angles(0, 0, math.pi / 2)

	local function click(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local cB = item.colors[1] or BODY
		local cS = item.colors[2] or STEEL
		local c = G.fxColor(item.fx, cB)
		local P = S.ground(G.pos(e))
		local L = 2.9
		local body = S.part({ shape = "Cylinder", size = Vector3.new(7, 1.3, 1.3), color = cB, life = L })
		local tip = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 0.7, 0.7), color = cS, mat = "Metal", life = L })
		local button = S.part({ shape = "Cylinder", size = Vector3.new(0.9, 1, 1), color = cS, mat = "Metal", life = L })
		local lead = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 0.3, 0.3), color = LEAD, mat = "Slate", life = L })
		-- st.tipY = altezza della punta d'acciaio, st.len = mina fuori, st.press = clic del bottone
		local st = { tipY = 9.5, len = 0.3, press = 0, wob = 0 }
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			local o = P + Vector3.new(math.sin(t * 50) * st.wob, 0, 0)
			local ty = st.tipY
			tip.CFrame = CFrame.new(o + UP * (ty + 0.7)) * VERT
			body.CFrame = CFrame.new(o + UP * (ty + 4.9)) * VERT
			button.CFrame = CFrame.new(o + UP * (ty + 8.8 - st.press)) * VERT
			if lead.Parent then
				lead.Size = Vector3.new(math.max(0.2, st.len), 0.3, 0.3)
				lead.CFrame = CFrame.new(o + UP * (ty - st.len / 2)) * VERT
			end
			return true
		end, L)
		S.warn(P, 3, 1.35, c)
		S.say(body, "TEMPERATO? NO: A CLIC!", cB, 0.7)
		for i = 1, 3 do
			G.after(0.2 + (i - 1) * 0.3, function()
				if not body.Parent then
					return
				end
				S.anim(0.12, function(a)
					st.press = math.sin(a * math.pi) * 0.6
				end)
				local l0, y0 = st.len, st.tipY
				S.anim(0.12, function(a)
					st.len = l0 + 1.6 * a
					st.tipY = y0 - 1.3 * a
				end)
				S.show("label", P + UP * (11 + i * 0.5), { tx = "CLIC!", c = cS, size = 0.6 + i * 0.1 })
			end, "portamine clic")
		end
		G.after(1.0, function()
			st.wob = 0.12
			S.say(body, "PREMO... PREMO...", cB, 0.5)
		end, "portamine preme")
		G.after(1.35, function()
			st.wob = 0
			if not u.alive then
				return
			end
			S.remove(lead)
			S.show("label", P + UP * 6, { tx = "CRAC!", c = LEAD, size = 1.2 })
			S.show("props", P + UP * 2, { mode = "cyl", c = LEAD, n = 6, size = 0.3 })
			S.hit(u, P, 3, 6 * k, { knock = 8, stun = 0.5, fx = item.fx, bag = w })
			-- le schegge: quattro pezzi di mina volano via, ognuno col suo cerchietto
			local seen = {}
			for i = 1, 4 do
				local a = i * math.pi / 2 + math.pi / 4
				local q = S.ground(P + Vector3.new(math.cos(a), 0, math.sin(a)) * 4.5)
				local bit = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 0.3, 0.3), color = LEAD, mat = "Slate", life = 1.2, cf = CFrame.new(P + UP * 3) })
				S.warn(q, 2.2, 0.55, c)
				S.fly(bit, P + UP * 3, q + UP * 0.3, 0.55, 3, function()
					S.fade(bit, 0.3)
					if not u.alive then
						return
					end
					local list = S.targets(u.team, q, 2.2)
					for j = 1, #list do
						local t = list[j].u
						if not seen[t] then
							seen[t] = true
							S.hitOne(u, t, 2 * k, { knock = 6, fx = item.fx, bag = w })
						end
					end
				end, 2)
			end
			S.anim(0.4, function(a)
				st.tipY = 5.6 + 5 * a
			end)
		end, "portamine crac")
		G.after(2.3, function()
			S.fade(body, 0.4)
			S.fade(tip, 0.4)
			S.fade(button, 0.4)
		end, "portamine via")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			click(ps, item, w)
		end,
	}
end
