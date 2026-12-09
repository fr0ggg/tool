-- SCI (stella G, cavalcatura): gli sci partono in discesa come sempre. Ogni tanto frenano a spazzaneve e
-- piantano uno slalom fino al nemico: due paletti (rosso e blu) a zig-zag, ognuno col suo cerchio, e in
-- fondo il traguardo. "VIA!": gli sci curvano attorno ai paletti alzando spruzzi di neve che travolgono chi
-- c'e' vicino, poi all'ultimo paletto saltano: "SCHUSS!" e atterrano sul nemico in una nuvola di neve
-- che rallenta. I paletti si piegano e tornano su con un "FLAP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SNOW = Color3.fromRGB(240, 248, 255)
	local RED = Color3.fromRGB(230, 40, 40)
	local BLUE = Color3.fromRGB(40, 90, 230)

	local function slalom(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or RED)
		S.hold(me, 2.8)
		local from = me.pos
		local tp = S.ground(G.pos(t))
		local d = G.flatDir(from, tp)
		me.facing = d
		local side = Vector3.new(-d.Z, 0, d.X)
		S.say(model, "SPAZZANEVE!", SNOW, 0.5)
		S.fx("poof", { c = SNOW, pos = from, r = 2 })
		-- i due paletti a zig-zag e il traguardo (la mira si blocca qui)
		local gates = {
			S.ground(from:Lerp(tp, 0.35) + side * 3),
			S.ground(from:Lerp(tp, 0.7) - side * 3),
		}
		local poles = {}
		for i = 1, 2 do
			local col = (i == 1) and RED or BLUE
			local pole = S.part({ size = Vector3.new(0.3, 4.5, 0.3), color = col, life = 3 })
			local flag = S.part({ size = Vector3.new(0.1, 1.2, 1.4), color = col, mat = "Fabric", life = 3 })
			poles[i] = { pole = pole, flag = flag, bend = 0, at = gates[i] }
			S.warn(gates[i], 3.5, 0.9, col)
		end
		S.warn(tp, 5, 1.3, SNOW)
		S.loop(function(dt, tt)
			for i = 1, 2 do
				local p = poles[i]
				if not p.pole.Parent then
					return false
				end
				local rise = math.min(1, tt / 0.25)
				local cf = CFrame.new(p.at + UP * (2.25 * rise)) * CFrame.Angles(0, 0, p.bend)
				p.pole.CFrame = cf
				p.flag.CFrame = cf * CFrame.new(0, 1.4, 0.7) * CFrame.Angles(math.sin(tt * 12) * 0.2, 0, 0)
			end
			return tt < 2.9
		end, 3)
		G.after(0.35, function()
			S.say(model, "VIA!", c, 0.5)
		end, "sci via")
		-- la discesa: curva attorno ai paletti, poi il salto sul traguardo
		local path = { from, gates[1] - side * 1.5, gates[2] + side * 1.5, tp }
		local seen = {}
		local prev = from
		G.after(0.9, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			S.fx("dash", { model = model, c = SNOW })
			S.anim(1, function(a)
				if not me.alive then
					return
				end
				local seg = math.min(3, math.floor(a * 3) + 1)
				local f = a * 3 - (seg - 1)
				local p = path[seg]:Lerp(path[seg + 1], f)
				local hop = (seg == 3) and (6 * 4 * f * (1 - f)) or 0
				me.pos = S.ground(p) + UP * hop
				me.facing = G.flatDir(path[seg], path[seg + 1])
				if seg < 3 then
					S.sweep(me, prev, me.pos, 2.5, 4 * k, { knock = 25, fx = item.fx, bag = rec }, seen)
				end
				prev = me.pos
			end, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				me.pos = tp
				S.fx("poof", { c = SNOW, pos = tp, r = 5 })
				S.show("label", tp + UP * 5, { tx = "SCHUSS!", c = c, size = 1.3 })
				S.shake(tp, 0.8)
				S.hit(me, tp, 5, 9 * k, { knock = 35, up = 15, slow = 1.5, fx = item.fx, bag = rec })
			end)
		end, "sci discesa")
		-- passando, ogni paletto si piega e torna su
		for i = 1, 2 do
			G.after(0.9 + (i - 0.5) / 3, function()
				local p = poles[i]
				if not p.pole.Parent then
					return
				end
				S.fx("poof", { c = SNOW, pos = p.at, r = 2.5 })
				S.show("label", p.at + UP * 5, { tx = "FLAP!", c = SNOW, size = 0.7 })
				S.anim(0.5, function(a)
					p.bend = math.sin(a * math.pi * 3) * 0.6 * (1 - a) * (i == 1 and 1 or -1)
				end)
			end, "sci paletto")
		end
		G.after(2.4, function()
			for i = 1, 2 do
				S.fade(poles[i].pole, 0.4)
				S.fade(poles[i].flag, 0.4)
			end
		end, "sci fine")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 28,
				pause = 2.8,
				fn = function(me, t)
					return slalom(me, t, rec)
				end,
			}
		end,
	}
end
