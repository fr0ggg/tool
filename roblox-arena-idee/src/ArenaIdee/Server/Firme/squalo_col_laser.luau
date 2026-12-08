-- SQUALO COL LASER (stella C): sulla testa dello squalo c'e' un cannone laser vero (canna e mirino che
-- lo seguono). Mossa: lo squalo si ferma, il cannone si allunga con un "CLAK-CLAK" e un puntino rosso
-- si posa sul nemico, con il filo del mirino che lo segue tremolando. Il puntino diventa fisso
-- (la riga rossa a terra mostra il tiro): "PEW...ZAAAP!" parte un raggio che attraversa tutta la fila
-- fino in fondo. Poi la canna fuma, "SURRISCALDATO!", e si ritira.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(255, 30, 50)
	local METAL = Color3.fromRGB(90, 95, 110)

	local function snipe(me, t, rec, gun)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or RED)
		S.hold(me, 2.8)
		gun.len = 1
		S.say(model, "CLAK-CLAK", METAL, 0.6)
		S.anim(0.3, function(a)
			gun.len = 1 + a * 1.6
		end)

		-- 1) puntino rosso che segue il nemico (0,6 s), poi si blocca
		local dot = S.part({ size = Vector3.new(0.6, 0.6, 0.6), shape = "Ball", color = c, neon = true, life = 2 })
		local sight = S.part({ size = Vector3.new(0.06, 0.06, 1), color = c, neon = true, transp = 0.5, life = 2 })
		local lockAt = nil
		local range = 50
		S.anim(1.0, function(a)
			if not (me.alive and dot.Parent) then
				return
			end
			if a < 0.6 and t.alive then
				lockAt = G.pos(t) + Vector3.new(math.sin(a * 40) * 0.3, 0.5, math.cos(a * 37) * 0.3)
			end
			if lockAt then
				me.facing = G.flatDir(me.pos, lockAt)
				local from = gun.tip()
				dot.CFrame = CFrame.new(lockAt)
				sight.Size = Vector3.new(0.06, 0.06, (lockAt - from).Magnitude)
				sight.CFrame = CFrame.lookAt((from + lockAt) / 2, lockAt)
			end
		end)
		S.seq({
			{ 0.6, function()
				if lockAt and me.alive then
					local d = G.flatDir(me.pos, lockAt)
					S.warn(S.ground(lockAt), 2.5, 0.5, c)
					for i = 1, 5 do
						S.warn(S.ground(me.pos + d * (i * 9)), 2, 0.5, c)
					end
				end
			end },
			-- 2) il raggio attraversa la fila
			{ 1.1, function()
				S.remove(dot)
				S.remove(sight)
				if not (lockAt and me.alive and S.alive(rec)) then
					return
				end
				local from = gun.tip()
				local d = (lockAt - from).Unit
				local to = from + d * range
				S.say(model, "PEW...ZAAAP!", c, 0.8)
				S.fx("line", { big = true, from = from, to = to, c = c, w = 1.2 })
				S.fx("muzzle", { pos = from, c = c })
				S.line(me, from, to, 1.6, 10 * k, { knock = 30, fx = item.fx, bag = rec })
			end },
			-- 3) surriscaldato
			{ 1.6, function()
				if me.alive then
					S.show("smoke", gun.tip(), { c = Color3.fromRGB(90, 90, 90), n = 4 })
					S.say(model, "SURRISCALDATO!", Color3.fromRGB(255, 170, 60), 0.9)
					S.anim(0.4, function(a)
						gun.len = 2.6 - a * 1.6
					end)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			-- il cannone sulla testa (2 pezzi che seguono lo squalo)
			local h = math.clamp(u.height or 2, 1.5, 6)
			local box = S.part({ size = Vector3.new(0.9, 0.7, 1.2), color = METAL, mat = "Metal", life = 30 })
			local barrel = S.part({ size = Vector3.new(0.35, 0.35, 1), color = Color3.fromRGB(50, 50, 60), mat = "Metal", life = 30 })
			local gun = { len = 1 }
			local function top()
				local f = u.facing or Vector3.new(0, 0, -1)
				return u.pos + UP * ((u.hover or 0) + h * 0.95) + f * 0.2, f
			end
			function gun.tip()
				local p, f = top()
				return p + f * (0.6 + gun.len) + UP * 0.1
			end
			S.loop(function()
				if not (u.alive and u.model and u.model.Parent and S.alive(rec)) then
					S.remove(box)
					S.remove(barrel)
					return false
				end
				local p, f = top()
				box.CFrame = S.face(p, f)
				barrel.Size = Vector3.new(0.35, 0.35, gun.len)
				barrel.CFrame = S.face(p + f * (0.6 + gun.len / 2) + UP * 0.1, f)
				return true
			end, 30)
			u.special = {
				every = 6,
				range = 30,
				pause = 2.6,
				fn = function(me, t)
					return snipe(me, t, rec, gun)
				end,
			}
		end,
	}
end
