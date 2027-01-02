-- MOTO D'ACQUA (stella E, cavalcatura): carica come sempre. Ogni tanto da' gas "BRRRUM!" e parte a
-- zig-zag anche sulla terra: la scia a S si accende per terra (l'avviso) e dietro di lei si alza un'onda
-- alta che bagna e spinge di lato chi c'e' vicino ("SPLASH!"). In fondo frena di colpo con una
-- sterzata "SKRIII!": il ventaglio davanti si accende e un attimo dopo spruzza acqua sui nemici.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SEA = Color3.fromRGB(70, 170, 255)
	local FOAM = Color3.fromRGB(225, 245, 255)

	local function surf(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[3] or SEA)
		S.hold(me, 3)
		local A = me.pos
		local dir = G.flatDir(A, G.pos(t))
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local len = math.clamp((G.pos(t) - A).Magnitude + 6, 14, 28)
		-- la scia a S: tre punti che zigzagano fino oltre il nemico
		local pts = { A }
		for i = 1, 3 do
			local sgn = (i == 2) and -1 or 1
			pts[#pts + 1] = S.ground(A + dir * (len * i / 3) + side * ((i == 3) and 0 or sgn * 4))
		end
		for i = 1, 3 do
			S.fx("line", { from = pts[i] + UP * 0.2, to = pts[i + 1] + UP * 0.2, c = c, w = 2.2 })
		end
		S.warn(pts[2], 3, 0.8, c)
		S.warn(pts[3], 3, 0.8, c)
		S.say(model, "BRRRUM!", item.colors[1] or Color3.fromRGB(255, 220, 40), 0.9)
		S.show("smoke", me, { c = FOAM, n = 6 })
		G.after(0.8, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			local seen = {}
			local last = A + UP * 1.5
			local dropped = 0
			S.anim(0.7, function(a)
				if not me.alive then
					return
				end
				local f = a * 3
				local i = math.min(3, math.floor(f) + 1)
				local p = pts[i]:Lerp(pts[i + 1], f - (i - 1))
				me.pos = S.ground(p)
				me.facing = G.flatDir(pts[i], pts[i + 1])
				-- l'onda: un muro d'acqua che si alza e ricade dietro la moto
				if a * 6 >= dropped + 1 and dropped < 6 then
					dropped = dropped + 1
					local wcf = S.face(me.pos, me.facing)
					local wave = S.part({ size = Vector3.new(1.2, 0.5, 4), cf = wcf, color = c, transp = 0.35, mat = "Glass", life = 1.3 })
					S.anim(1.1, function(b)
						if wave.Parent then
							local hh = math.sin(b * math.pi) * 5
							wave.Size = Vector3.new(1.2, 0.5 + hh, 4 + b * 2)
							wave.CFrame = wcf * CFrame.new(0, hh / 2, 0)
							wave.Transparency = 0.35 + b * 0.6
						end
					end)
				end
				local np = me.pos + UP * 1.5
				local hits = S.sweep(me, last, np, 3.5, 6 * k, { knock = 10, fx = item.fx, bag = rec }, seen)
				for j = 1, #hits do
					local o = hits[j]
					local s = G.flatDir(np, G.pos(o))
					G.knock(o, s * 60 + UP * 18)
					S.show("label", G.pos(o) + UP * 3, { tx = "SPLASH!", c = FOAM })
				end
				last = np
			end, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				-- sterzata e ventaglio d'acqua
				local fdir = dir
				S.say(model, "SKRIII!", FOAM, 0.8)
				S.fx("cone", { c = c, dir = fdir, from = me.pos + UP, range = 12 })
				S.warn(S.ground(me.pos + fdir * 6), 6, 0.6, c)
				G.after(0.6, function()
					if not (me.alive and S.alive(rec)) then
						return
					end
					S.show("props", me.pos + fdir * 3 + UP * 2, { c = c, n = 12, mode = "ball" })
					local n = S.cone(me, me.pos, fdir, 13, 100, 7 * k, { knock = 45, slow = 1.5, fx = item.fx, bag = rec })
					if n > 0 then
						S.show("label", me.pos + fdir * 6 + UP * 4, { tx = "SPRUZZO!", c = c })
					end
				end, "spruzzo")
			end)
		end, "zigzag")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 30,
				pause = 2.6,
				next = G.now() + 0.8,
				fn = function(me, t)
					return surf(me, t, rec)
				end,
			}
		end,
	}
end
