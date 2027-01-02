-- SCARAFAGGIO FINTO (stella O, summon): i cinque scarafaggi di gomma a molla corrono addosso ai nemici come
-- sempre. Ogni tanto uno si ferma e fa scivolare accanto al nemico un PACCHETTO REGALO col fiocco: "APRIMI, DAI!".
-- Il pacco trema tutto (il cerchio avvisa), il coperchio salta e ne schizza fuori uno SCARAFAGGIONE di gomma
-- su una molla, "IIIH!", che gli rimbalza sul naso e lo lascia confuso. Poi ciondola avanti e indietro e fa
-- "SQUIIK!" come un giocattolo da vasca. Era solo uno scherzo!
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BOX = Color3.fromRGB(80, 170, 240)
	local RIBBON = Color3.fromRGB(255, 220, 60)
	local SPRING = Color3.fromRGB(200, 200, 210)
	local NS = 4

	local function regalo(me, t, rec)
		if rec.sfBusy or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		rec.sfBusy = true
		local item = rec.item
		local k = S.mul(item)
		local cB = item.colors[1] or Color3.fromRGB(90, 55, 30)
		local cD = item.colors[2] or Color3.fromRGB(30, 25, 20)
		local c = G.fxColor(item.fx, Color3.fromRGB(200, 120, 255))
		local P = S.ground(G.pos(t))
		local d = G.flatDir(G.pos(me), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local B = P - d * 2.6
		local L = 2.9
		S.hold(me, 1)
		local box = S.part({ size = Vector3.new(2.2, 1.8, 2.2), color = BOX, life = L })
		local lid = S.part({ size = Vector3.new(2.5, 0.4, 2.5), color = BOX, life = L })
		local rib = S.part({ size = Vector3.new(0.5, 1.9, 2.3), color = RIBBON, life = L })
		local bow = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = RIBBON, life = L })
		local coils = {}
		for i = 1, NS do
			coils[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 1.1, 1.1), color = SPRING, mat = "Metal", life = L })
		end
		local body = S.part({ size = Vector3.new(1.8, 0.9, 2.6), color = cB, mat = "SmoothPlastic", life = L })
		local head = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = cD, life = L })
		local antL = S.part({ size = Vector3.new(0.12, 0.12, 1.6), color = cD, life = L })
		local antR = S.part({ size = Vector3.new(0.12, 0.12, 1.6), color = cD, life = L })
		-- pos = pacco; shake = tremarella; ext = quanto e' uscita la molla; wob = dondolio; lidY = coperchio
		local st = { pos = G.pos(me), shake = 0, ext = 0, wob = 0, lidY = 0 }
		S.loop(function(dt, tt)
			if not box.Parent then
				return false
			end
			local j = Vector3.new(math.sin(tt * 47), 0, math.cos(tt * 39)) * 0.12 * st.shake
			local base = CFrame.lookAt(st.pos + j, st.pos + j + d)
			box.CFrame = base * CFrame.new(0, 0.9, 0)
			rib.CFrame = box.CFrame
			lid.CFrame = base * CFrame.new(0, 2 + st.lidY, -st.lidY * 0.4) * CFrame.Angles(st.lidY * 0.5, 0, 0)
			bow.CFrame = lid.CFrame * CFrame.new(0, 0.5, 0)
			local top = st.pos + UP * 1.8
			local tip = top:Lerp(P + UP * 3, st.ext) + UP * (st.ext * 1.5) + d:Cross(UP) * math.sin(tt * 10) * st.wob
			for i = 1, NS do
				local f = (i - 0.5) / NS
				coils[i].CFrame = CFrame.new(top:Lerp(tip, f) + d * (i % 2 == 0 and 0.15 or -0.15)) * CFrame.Angles(0, 0, math.pi / 2)
			end
			local hc = CFrame.lookAt(tip, tip + d) * CFrame.Angles(-0.5, 0, 0)
			body.CFrame = hc
			head.CFrame = hc * CFrame.new(0, 0, -1.5)
			antL.CFrame = hc * CFrame.new(-0.35, 0.4, -2.4) * CFrame.Angles(0.5, -0.3 + math.sin(tt * 20) * 0.2, 0)
			antR.CFrame = hc * CFrame.new(0.35, 0.4, -2.4) * CFrame.Angles(0.5, 0.3 - math.sin(tt * 20) * 0.2, 0)
			return true
		end, L)
		local p0 = st.pos
		S.anim(0.35, function(a)
			st.pos = S.ground(p0:Lerp(B, a))
		end)
		S.say(B + UP * 4, "APRIMI, DAI!", RIBBON, 0.8)
		S.warn(P, 3.4, 0.95, c)
		S.seq({
			{ 0.4, function()
				st.shake = 1
				S.show("label", B + UP * 4.5, { tx = "?", c = BOX, size = 0.8 })
			end },
			{ 0.95, function()
				if not (S.alive(rec) and box.Parent) then
					return
				end
				st.shake = 0
				S.anim(0.15, function(a)
					st.lidY = 3 * a
					st.ext = S.ease.back(a)
				end)
				S.show("label", P + UP * 6, { tx = "IIIH!", c = c, size = 1.3 })
				local _, list = S.hit(me, P, 3.4, 6 * k, { knock = 14, up = 6, fx = item.fx, bag = rec })
				for n = 1, #(list or {}) do
					S.status(list[n].u, "confuse", 1.5, 1, me)
				end
				st.wob = 1.2
			end },
			{ 1.7, function()
				S.say(head, "SQUIIK!", RIBBON, 0.7)
				S.show("glyphs", P + UP * 4, { tx = "HAHA", c = RIBBON, n = 5, mode = "rise" })
			end },
			{ 2.35, function()
				local all = { box, lid, rib, bow, body, head, antL, antR }
				for i = 1, NS do
					all[#all + 1] = coils[i]
				end
				for i = 1, #all do
					if all[i].Parent then
						S.fade(all[i], 0.4)
					end
				end
				rec.sfBusy = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			rec.sfN = (rec.sfN or 0) + 1
			if rec.sfN ~= 1 then
				return
			end
			u.special = {
				every = 7,
				range = 30,
				pause = 1,
				next = G.now() + 0.6,
				fn = function(me, t)
					return regalo(me, t, rec)
				end,
			}
		end,
	}
end
