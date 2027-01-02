-- LAMPIONAIO (stella K, shoot): le fiammate partono come sempre. Al primo colpo e poi ogni quattro, attorno
-- al nemico spuntano tre vecchi LAMPIONI a gas, spenti. La lunga pertica con la fiammella in punta passa da
-- uno all'altro e li accende: "TIC... FLOP!", e ogni lampione disegna per terra la sua pozza di luce calda
-- (l'avviso) che scotta. Poi "LUCE PIENA!": i tre lampioni sparano un raggio sul nemico in mezzo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local IRON = Color3.fromRGB(35, 40, 45)
	local GLASS = Color3.fromRGB(200, 210, 200)
	local FLAME = Color3.fromRGB(255, 190, 80)
	local H = 9

	local function lamps(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local cI = item.colors[1] or IRON
		local c = G.fxColor(item.fx, FLAME)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local L = 3.1
		local posts = {}
		for i = 1, 3 do
			local a = math.atan2(d.Z, d.X) + i * math.pi * 2 / 3
			local v = Vector3.new(math.cos(a), 0, math.sin(a))
			local q = P + v * 5.5
			local pole = S.part({ size = Vector3.new(0.5, H, 0.5), cf = CFrame.new(q - UP * H / 2), color = cI, mat = "Metal", life = L })
			local lamp = S.part({ size = Vector3.new(1.4, 1.8, 1.4), cf = CFrame.new(q - UP), color = GLASS, transp = 0.4, life = L })
			local cap = S.part({ shape = "Wedge", size = Vector3.new(1.8, 0.7, 1.8), cf = CFrame.new(q - UP * 0.2), color = cI, mat = "Metal", life = L })
			posts[i] = { pole = pole, lamp = lamp, cap = cap, q = q, v = v }
			S.anim(0.3, function(t)
				local y = (H + 2) * (S.ease.out(t) - 1)
				pole.CFrame = CFrame.new(q + UP * (H / 2 + y))
				lamp.CFrame = CFrame.new(q + UP * (H + 0.9 + y))
				cap.CFrame = CFrame.new(q + UP * (H + 2.15 + y))
			end)
		end
		-- la pertica: asta lunga con la fiammella in punta
		local rod = S.part({ size = Vector3.new(0.25, 0.25, 9), color = Color3.fromRGB(120, 85, 50), mat = "Wood", life = 1.8 })
		local tip = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = c, neon = true, life = 1.8 })
		local st = { at = posts[1].q + UP * (H + 0.9) - posts[1].v * 1 }
		S.loop(function(dt, t)
			if not rod.Parent then
				return false
			end
			local tipPos = st.at + UP * math.sin(t * 12) * 0.1
			local back = tipPos - UP * 4 - d * 7
			rod.CFrame = CFrame.lookAt((tipPos + back) / 2, tipPos)
			rod.Size = Vector3.new(0.25, 0.25, (tipPos - back).Magnitude)
			tip.CFrame = CFrame.new(tipPos)
			return t < 1.75
		end, 1.8)
		S.say(u.model, "SI ACCENDE LA SERA!", c, 0.8)
		for i = 1, 3 do
			local p = posts[i]
			local t0 = 0.35 + (i - 1) * 0.3
			G.after(t0, function()
				local from = st.at
				local to = p.q + UP * (H + 0.9) - p.v * 1
				S.anim(0.2, function(a)
					st.at = from:Lerp(to, a)
				end)
			end, "lampionaio pertica")
			local spot = P + p.v * 2
			G.after(t0 + 0.2, function()
				if not p.lamp.Parent then
					return
				end
				p.lamp.Color = c
				p.lamp.Material = Enum.Material.Neon
				S.say(p.lamp, "TIC... FLOP!", c, 0.5)
				S.part({ shape = "Cylinder", size = Vector3.new(0.1, 6, 6), cf = CFrame.new(spot + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2), color = c, neon = true, transp = 0.65, life = L - t0 - 0.2 })
				S.warn(spot, 3, 0.6, c)
			end, "lampionaio accende")
			G.after(t0 + 0.8, function()
				if u.alive then
					S.hit(u, spot, 3, 2 * k, { knock = 3, burn = 1, fx = item.fx, bag = w })
				end
			end, "lampionaio pozza")
		end
		S.seq({
			{ 1.45, function()
				P = S.ground(G.pos(e))
				S.warn(P, 4, 0.75, c)
				S.show("label", P + UP * 9, { tx = "LUCE PIENA!", c = c, size = 1.1 })
			end },
			{ 2.2, function()
				for i = 1, 3 do
					local p = posts[i]
					S.fx("line", { big = true, c = c, from = p.lamp.Position, to = P + UP * 2, w = 0.8 })
				end
				if not u.alive then
					return
				end
				S.show("flash", P, { c = c, r = 10 })
				S.fx("blast", { c = c, pos = P + UP, r = 4 })
				S.hit(u, P, 4, 8 * k, { knock = 14, up = 10, burn = 2, fx = item.fx, bag = w })
			end },
			{ 2.6, function()
				for i = 1, 3 do
					S.fade(posts[i].pole, 0.4)
					S.fade(posts[i].lamp, 0.4)
					S.fade(posts[i].cap, 0.4)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			lamps(ps, item, w)
		end,
	}
end
