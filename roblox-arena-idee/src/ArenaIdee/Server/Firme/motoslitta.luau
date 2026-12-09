-- MOTOSLITTA (stella F, cavalcatura): la motoslitta travolge come sempre, ma ogni tanto si ferma, si
-- gira e mostra il sedere al nemico. "VROOM! VROOM!": sgasa sul posto tremando e sbuffando fumo,
-- mentre dietro si accende il ventaglio azzurro (l'avviso). Poi il cingolo spara una coda di neve
-- gelata enorme che investe chi c'e' dietro e lo rallenta, e una seconda sgasata gli rovescia in
-- testa un cumulo di neve: "BRRR!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SNOW = Color3.fromRGB(240, 248, 255)
	local ICE = Color3.fromRGB(140, 200, 255)
	local SMOKE = Color3.fromRGB(90, 90, 95)

	local function plume(me, from, dir, n)
		for i = 1, n do
			local spread = (i / n - 0.5) * 1.2
			local d = (dir + Vector3.new(-dir.Z, 0, dir.X) * spread).Unit
			local blob = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = SNOW, mat = "Snow", life = 1 })
			S.fly(blob, from + UP, S.ground(from + d * (8 + (i % 3) * 4)) + UP * 0.5, 0.45, 5, function()
				S.remove(blob)
			end)
		end
	end

	local function burnout(me, t, rec)
		if me.busy or not (me.model and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, ICE)
		me.busy = true
		me.dash = nil
		S.hold(me, 2.8)
		local A = me.pos
		local P = S.ground(G.pos(t))
		local dir = G.flatDir(A, P)
		local R = math.clamp((P - A).Magnitude + 4, 12, 22)
		S.say(me.model, "VROOM! VROOM!", Color3.fromRGB(255, 220, 60), 0.9)
		for i = 1, 3 do
			S.warn(A + dir * (R * i / 3.3), 2 + i * 1.8, 0.8, c)
		end
		-- si gira di schiena e trema sgasando
		S.anim(1.0, function(a)
			if me.alive then
				me.facing = -dir
				me.hover = math.abs(math.sin(a * 60)) * 0.3
			end
		end)
		for i = 1, 3 do
			G.after(i * 0.25, function()
				if me.alive then
					S.show("smoke", me.pos + UP * 1.5 + dir * 1.5, { c = SMOKE, n = 3 })
				end
			end, "sgasata")
		end
		S.seq({
			{ 0.8, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", A + dir * 6 + UP * 4, { tx = "SPRUUUSH!", c = SNOW })
				plume(me, A + dir * 2, dir, 8)
				S.cone(me, A, dir, R, 50, 6 * k, { knock = 30, slow = 2, fx = item.fx, bag = rec })
				P = S.ground(t.alive and G.pos(t) or P)
				S.warn(P, 4, 0.7, SNOW)
			end },
			{ 1.5, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				-- il cumulo di neve che cade in testa
				local heap = S.part({ shape = "Ball", size = Vector3.new(5, 3.5, 5), color = SNOW, mat = "Snow", life = 1.6 })
				S.fly(heap, P + UP * 12, P + UP * 1.2, 0.25, 0, function()
					if not (me.alive and S.alive(rec)) then
						S.remove(heap)
						return
					end
					S.show("label", P + UP * 5, { tx = "BRRR!", c = c })
					S.fx("poof", { pos = P, r = 4, c = SNOW })
					S.hit(me, P, 4, 5 * k, { knock = 10, freeze = 0.8, fx = item.fx, bag = rec })
					S.fade(heap, 0.8)
				end)
			end },
			{ 2.4, function()
				me.busy = nil
				me.hover = 0
				S.release(me)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = { every = 7, range = 25, pause = 1, next = G.now() + 0.3, fn = function(me, target)
				return burnout(me, target, rec)
			end }
		end,
	}
end
