-- STRUZZO (stella E, cavalcatura): lo struzzo carica come sempre, ma ogni tanto fa la sua corsa a
-- passi lunghissimi: la corsia di sabbia si segna a terra, poi parte e travolge chi c'e' in mezzo,
-- lasciando impronte a tre dita. In fondo frena e infila la testa sotto terra ("NON CI SONO!"):
-- per 1 s non prende danni (cerchio di sabbia attorno, l'avviso), poi la tira fuori con un
-- "PFUAH!" e uno spruzzo di sabbia negli occhi di chi e' vicino. Lo fa anche quando lo colpiscono.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SAND = Color3.fromRGB(225, 195, 130)
	local PINK = Color3.fromRGB(255, 150, 170)

	-- testa sotto terra: 1 s invulnerabile, poi spruzzo di sabbia
	local function bury(me, rec)
		local model = me.model
		if me.buried or not (me.alive and model and model.Parent and S.alive(rec)) then
			return
		end
		local k = S.mul(rec.item)
		local c = G.fxColor(rec.item.fx, SAND)
		me.buried = true
		me.invulnerable = true
		local at = me.pos
		S.hold(me, 1.1)
		S.pose(model, "Head", CFrame.new(0, -1.2, -0.6) * CFrame.Angles(math.rad(-75), 0, 0), 0.15)
		S.say(model, "NON CI SONO!", PINK, 0.9)
		local mound = S.part({ shape = "Ball", size = Vector3.new(3, 1.4, 3), pos = S.ground(at + me.facing * 2) + UP * 0.2, color = c, mat = "Sand", life = 1.3 })
		S.warn(at, 6, 1, c)
		S.seq({ { 1, function()
			me.invulnerable = nil
			S.remove(mound)
			if not (me.alive and model.Parent) then
				return
			end
			S.pose(model, "Head", CFrame.new(), 0.15)
			S.say(model, "PFUAH!", PINK, 0.6)
			S.show("props", at + UP * 1.5, { c = c, n = 10, mode = "ball" })
			S.fx("blast", { pos = at, r = 6, c = c })
			local _, list = S.hit(me, at, 6, 5 * k, { knock = 35, fx = rec.item.fx, bag = rec })
			for i = 1, #list do
				S.status(list[i].u, "confuse", 1.2, 1, me)
			end
			G.after(2, function()
				me.buried = nil
			end, "struzzo")
		end } })
	end

	local function sprint(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) or me.buried then
			return false
		end
		local k = S.mul(rec.item)
		local c = G.fxColor(rec.item.fx, SAND)
		S.hold(me, 2.8)
		local from = me.pos
		local dir = G.flatDir(from, G.pos(t))
		local gap = Vector3.new(G.pos(t).X - from.X, 0, G.pos(t).Z - from.Z).Magnitude
		local len = math.min(gap + 6, 28)
		local to = S.ground(from + dir * len)
		me.facing = dir
		S.say(model, "PASSO LUNGO!", PINK, 0.7)
		local lane = S.part({ size = Vector3.new(3.5, 0.1, len), cf = S.face((from + to) / 2 + UP * 0.06, dir), color = c, neon = true, transp = 0.55, life = 1.2 })
		local seen, steps, prev = {}, 0, from
		S.seq({ { 0.6, function()
			S.remove(lane)
			if not me.alive then
				return
			end
			S.anim(0.55, function(a)
				if not me.alive then
					return
				end
				local cur = S.ground(from:Lerp(to, a))
				me.pos = cur
				me.facing = dir
				me.hover = math.abs(math.sin(a * math.pi * 4)) * 1.5
				S.sweep(me, prev + UP * 2, cur + UP * 2, 2, 9 * k, { knock = 70, fx = rec.item.fx, bag = rec }, seen)
				prev = cur
				if a * len > steps * 4.5 and steps < 7 then
					steps = steps + 1
					S.part({ size = Vector3.new(1.2, 0.08, 1.4), cf = S.face(cur + UP * 0.05, dir), color = c, transp = 0.2, life = 2.5 })
				end
			end, function()
				me.hover = 0
				S.fx("thud", { pos = me.pos, r = 3 })
				S.release(me)
				bury(me, rec)
			end)
		end } })
		return true
	end

	return {
		onUnit = function(u, rec)
			-- quando lo colpiscono: testa sotto terra
			local last = u.lastHit
			S.loop(function()
				if not (u.alive and S.alive(rec)) then
					return false
				end
				if u.lastHit ~= last then
					last = u.lastHit
					bury(u, rec)
				end
				return true
			end, 40)
			u.special = {
				every = 6,
				range = 26,
				pause = 2.8,
				fn = function(me, t)
					return sprint(me, t, rec)
				end,
			}
		end,
	}
end
