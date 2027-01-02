-- FENICE DI GHIACCIO (stella M, mount): la fenice gelata carica e lascia la scia fredda come sempre. Ogni
-- tanto pero' grida "ANGELO DI NEVE!", si alza sopra il nemico e si butta a pancia in giu' nella neve:
-- "PUFF!". Sbatte le ali su e giu' per terra (ad ogni battuta l'impronta si allarga) e disegna un
-- gigantesco ANGELO DI NEVE. Poi salta su, "PERFETTO!", e l'impronta diventa ghiaccio e scoppia: "CRIIK!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ICE = Color3.fromRGB(170, 225, 255)
	local SNOW = Color3.fromRGB(245, 250, 255)
	local NR = 4

	local function angel(me, t, rec)
		if me.angelo or not (me.alive and me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or ICE)
		local cS = item.colors[3] or SNOW
		me.angelo = true
		me.dash = nil
		S.hold(me, 2.7)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(G.pos(me), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local p0 = me.pos
		local h0 = me.hover or 0
		S.say(me.model, "ANGELO DI NEVE!", c, 0.8)
		S.warn(P, 6, 1.0, c)
		S.anim(0.5, function(a)
			if me.alive then
				me.pos = p0:Lerp(P - d * 1, a)
				me.hover = h0 + (10 - h0) * math.sin(a * math.pi / 2)
			end
		end)
		-- l'impronta: corpo, testa e i raggi delle ali (appaiono a ogni battuta)
		local L = 2.9
		local marks = {}
		local function flat(size, pos, look, transp)
			local p = S.part({ size = size, cf = CFrame.lookAt(pos, pos + look) , color = cS, transp = transp or 1, life = L, shadow = false })
			marks[#marks + 1] = p
			return p
		end
		flat(Vector3.new(2.6, 0.12, 4), P + UP * 0.07, d)
		flat(Vector3.new(1.8, 0.12, 1.8), P + d * 2.8 + UP * 0.07, d)
		local rays = {}
		for s = -1, 1, 2 do
			for i = 1, NR do
				local a = -0.5 + (i - 1) * 0.55
				local rd = side * s * math.cos(a) + d * math.sin(a)
				local o = P + d * 0.8 + side * s * 0.8 + rd * 2.6 + UP * 0.08
				rays[#rays + 1] = { p = flat(Vector3.new(1.3, 0.1, 5), o, rd), i = i }
			end
		end
		S.seq({
			{ 0.5, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.anim(0.25, function(a)
					if me.alive then
						me.hover = 10 * (1 - a * a)
					end
				end)
			end },
			{ 0.75, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 5, { tx = "PUFF!", c = cS, size = 1.2 })
				S.fx("poof", { c = cS, pos = P + UP, r = 4 })
				marks[1].Transparency = 0.2
				marks[2].Transparency = 0.2
				S.hit(me, P, 4.5, 6 * k, { knock = 12, slow = 1.5, fx = item.fx, bag = rec })
				S.warn(P, 6, 1.0, c)
			end },
			{ 0.85, function()
				for f = 1, 4 do
					G.after((f - 1) * 0.25, function()
						if not (me.alive and me.model and me.model.Parent and S.alive(rec)) then
							return
						end
						local up = (f % 2 == 1) and 1 or -1
						S.pose(me.model, "WingL", CFrame.Angles(0, 0, 0.9 * up), 0.18)
						S.pose(me.model, "WingR", CFrame.Angles(0, 0, -0.9 * up), 0.18)
						S.show("glyphs", P + UP * 2, { tx = "*", c = cS, n = 4 })
						for j = 1, #rays do
							if rays[j].i == f then
								rays[j].p.Transparency = 0.25
							end
						end
						if f == 2 or f == 4 then
							S.hit(me, P, 6, 2 * k, { knock = 8, slow = 1, fx = item.fx, bag = rec })
						end
					end, "fenice di ghiaccio ali")
				end
			end },
			{ 1.9, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.pose(me.model, "WingL", CFrame.new(), 0.2)
				S.pose(me.model, "WingR", CFrame.new(), 0.2)
				S.say(me.model, "PERFETTO!", cS, 0.7)
				S.anim(0.3, function(a)
					if me.alive then
						me.pos = (P - d * 1):Lerp(P - d * 6, a)
						me.hover = 6 * math.sin(a * math.pi)
					end
				end)
				for i = 1, #marks do
					if marks[i].Parent and marks[i].Transparency < 1 then
						marks[i].Color = c
						marks[i].Material = Enum.Material.Neon
					end
				end
				S.warn(P, 6.5, 0.6, c)
			end },
			{ 2.5, function()
				me.hover = h0
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 6, { tx = "CRIIK!", c = c, size = 1.3 })
				S.fx("spikes", { c = c, pos = P, r = 6 })
				S.hit(me, P, 6.5, 6 * k, { knock = 20, up = 10, freeze = 0.8, fx = item.fx, bag = rec })
				for i = 1, #marks do
					if marks[i].Parent then
						S.fade(marks[i], 0.35)
					end
				end
			end },
			{ 2.7, function()
				me.angelo = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = { every = 7, range = 35, pause = 2.7, next = G.now() + 0.4, fn = function(me, t)
				return angel(me, t, rec)
			end }
		end,
	}
end
