-- CANDELABRO (stella J, shoot): le tre fiammelle a ventaglio restano. Al primo colpo e poi ogni quattro
-- le tre fiamme si staccano dai bracci del candelabro e volano sopra il nemico, dove si mettono in
-- triangolo unite da fili di luce (a terra si accende il cerchio). "PLIC... PLIC...": gocciolano cera.
-- Poi "COLATA!": dal triangolo cade una cascata di cera calda che scotta e incolla chi e' sotto. "FFFU!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(240, 195, 70)
	local WAX = Color3.fromRGB(250, 240, 215)
	local FLAME = Color3.fromRGB(255, 160, 50)

	local function colata(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local wax = item.colors[2] or WAX
		local c = G.fxColor(item.fx, item.colors[3] or FLAME)
		local P = S.ground(G.pos(e))
		local from = (G.muzzle and G.muzzle(u)) or (u.root.Position + UP * 2)
		local R = 3.6
		local L = 2.9
		local fl, ln, spots = {}, {}, {}
		for i = 1, 3 do
			local a = i * 2.094
			spots[i] = P + UP * 7 + Vector3.new(math.cos(a), 0, math.sin(a)) * R
			fl[i] = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = c, neon = true, life = L, cf = CFrame.new(from) })
			ln[i] = S.part({ size = Vector3.new(0.15, 0.15, 1), color = c, neon = true, transp = 1, life = L })
			S.fly(fl[i], from, spots[i], 0.45, 4)
		end
		S.say(u.model, "SU, FIAMMELLE!", GOLD, 0.8)
		local st = { s = 1, on = false }
		S.loop(function(dt, t)
			if not (fl[1].Parent and u.alive) then
				return false
			end
			for i = 1, 3 do
				local f = fl[i]
				local b = 0.9 + math.sin(t * 18 + i * 2) * 0.15
				f.Size = Vector3.new(b, b * 1.3, b) * st.s
				if st.on and ln[i].Parent then
					local a = fl[i].Position
					local b2 = fl[i % 3 + 1].Position
					ln[i].Transparency = 0.3
					ln[i].Size = Vector3.new(0.15, 0.15, (b2 - a).Magnitude)
					ln[i].CFrame = CFrame.lookAt((a + b2) / 2, b2)
				end
			end
			return t < L
		end, L)
		S.seq({
			{ 0.5, function()
				if not u.alive then
					return
				end
				st.on = true
				S.warn(P, R + 0.8, 1.3, c)
				S.show("label", P + UP * 9.5, { tx = "PLIC... PLIC...", c = wax, size = 0.8 })
				-- gocce di prova: solo scena
				for i = 1, 3 do
					local drop = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = wax, life = 0.8 })
					S.fly(drop, spots[i], S.ground(spots[i]) + UP * 0.2, 0.4, 0, function()
						S.fx("pop", { c = wax, pos = S.ground(spots[i]), r = 1 })
						S.remove(drop)
					end)
				end
			end },
			{ 1.3, function()
				if u.alive then
					S.say(P + UP * 10, "COLATA!", c, 0.8)
					st.s = 1.6
				end
			end },
			{ 1.8, function()
				if not u.alive then
					return
				end
				local col = S.part({ shape = "Cylinder", size = Vector3.new(7, R * 2, R * 2), color = wax, mat = "Glass", transp = 0.15, life = 1.2,
					cf = CFrame.new(P + UP * 3.5) * CFrame.Angles(0, 0, math.pi / 2) })
				S.anim(0.5, function(a)
					if col.Parent then
						local h = 7 * (1 - a) + 0.3
						col.Size = Vector3.new(h, R * 2 + a, R * 2 + a)
						col.CFrame = CFrame.new(P + UP * (h / 2)) * CFrame.Angles(0, 0, math.pi / 2)
					end
				end, function()
					S.fade(col, 0.6)
				end)
				S.show("label", P + UP * 6, { tx = "SPLOF!", c = wax, size = 1.2 })
				local _, list = S.hit(u, P, R + 0.5, 9 * k, { knock = 4, burn = 1.5, fx = item.fx, bag = w })
				for j = 1, #(list or {}) do
					S.status(list[j].u, "glue", 1.5)
				end
			end },
			{ 2.3, function()
				for i = 1, 3 do
					if fl[i].Parent then
						S.show("smoke", fl[i].Position, { c = Color3.fromRGB(120, 120, 120), n = 2, r = 1 })
						S.fade(fl[i], 0.3)
					end
					if ln[i].Parent then
						S.fade(ln[i], 0.3)
					end
				end
				if u.alive then
					S.say(u.model, "FFFU!", GOLD, 0.6)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() - (w.ceraT or -10) < 3 then
				return
			end
			w.ceraT = G.now()
			colata(ps, item, w)
		end,
	}
end
