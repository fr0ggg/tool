-- MOZZARELLA IN CARROZZA (stella P, mount): la carrozza-panino che corre lasciando la scia filante resta.
-- Ogni tanto pero' inchioda davanti al nemico, "OPS... LE RUOTE!": le tre ruote di pane si staccano e
-- partono rotolando a ventaglio lungo le corsie accese, lasciando dietro fili di mozzarella che incollano.
-- La carrozza resta giu', sbilenca, poi fa un saltone e ricade di peso sul nemico: "SBADABAM!". Le ruote
-- tornano al loro posto: "RUOTE DI SCORTA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BREAD = Color3.fromRGB(225, 170, 90)
	local CHEESE = Color3.fromRGB(250, 248, 235)

	local function wheels(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cB = item.colors[1] or BREAD
		local cW = item.colors[2] or CHEESE
		local c = G.fxColor(item.fx, cW)
		S.hold(me, 2.9)
		local A = S.ground(me.pos)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		me.facing = d
		local reach = math.clamp((P - A).Magnitude + 5, 10, 22)
		local L = 2.9
		S.say(model, "OPS... LE RUOTE!", cB, 0.7)
		local list = {}
		for i = 1, 3 do
			local a = (i - 2) * 0.32
			local wd = (CFrame.Angles(0, a, 0) * CFrame.new(d)).Position
			wd = Vector3.new(wd.X, 0, wd.Z).Unit
			local lane = S.part({ size = Vector3.new(2.4, 0.15, reach), color = c, neon = true, transp = 0.45, life = 0.75 })
			lane.CFrame = CFrame.lookAt(A + wd * (reach / 2) + UP * 0.1, A + wd * reach + UP * 0.1)
			local wheel = S.part({ shape = "Cylinder", size = Vector3.new(0.9, 2.6, 2.6), color = cB, mat = "Sand", life = L })
			local trail = S.part({ size = Vector3.new(0.5, 0.25, 0.1), color = cW, transp = 0.1, life = L })
			list[i] = { dir = wd, wheel = wheel, trail = trail, seen = {}, prev = A }
		end
		local st = { roll = 0, back = 0, hop = 0, on = true }
		S.loop(function(dt, tt)
			if not (st.on and list[1].wheel.Parent) then
				return false
			end
			local side0 = Vector3.new(-d.Z, 0, d.X)
			local M = S.ground(me.pos)
			for i = 1, 3 do
				local w = list[i]
				local home = M + side0 * ((i - 2) * 1.8) + UP * 1.3
				local far = A + w.dir * reach + UP * 1.3
				local pos = home:Lerp(far, st.roll):Lerp(home, st.back)
				local spinA = (st.roll - st.back) * reach / 1.3
				w.wheel.CFrame = CFrame.lookAt(pos, pos + w.dir) * CFrame.Angles(-spinA, 0, 0) * CFrame.Angles(0, math.pi / 2, 0)
				local len = math.max(0.1, (pos - home).Magnitude)
				w.trail.Size = Vector3.new(0.5, 0.25, len)
				w.trail.CFrame = CFrame.lookAt((home + pos) / 2 - UP * 1.1, pos - UP * 1.1)
				if st.roll > 0 and st.roll < 1 and st.back == 0 then
					local hits = S.sweep(me, w.prev, pos, 1.6, 3 * k, { knock = 6, fx = item.fx, bag = rec }, w.seen)
					for j = 1, #hits do
						S.status(hits[j], "glue", 1.2, 1, me)
					end
				end
				w.prev = pos
			end
			return S.alive(rec) and me.alive
		end, L)
		S.seq({
			{ 0.65, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("label", A + UP * 6, { tx = "ROTOLA!", c = cB, size = 1 })
				S.anim(0.55, function(a)
					st.roll = S.ease.out(a)
				end)
			end },
			{ 1.2, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				P = S.ground(t.alive and G.pos(t) or P)
				S.warn(P, 5, 0.75, c)
				S.say(model, "HOPLA'...", cW, 0.6)
				local h0 = me.hover or 0
				S.anim(0.75, function(a)
					if me.alive then
						me.pos = S.ground(A:Lerp(P, a))
						me.hover = h0 + 9 * 4 * a * (1 - a)
					end
				end, function()
					me.hover = h0
				end)
			end },
			{ 1.95, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("label", P + UP * 7, { tx = "SBADABAM!", c = cB, size = 1.5 })
				S.fx("quake", { pos = P, r = 5 })
				S.show("props", P + UP, { mode = "cube", c = cB, c2 = cW, n = 8, size = 0.6 })
				S.shake(P, 0.7)
				S.hit(me, P, 5, 9 * k, { knock = 14, up = 8, fx = item.fx, bag = rec })
				S.anim(0.5, function(a)
					st.back = a
				end)
			end },
			{ 2.5, function()
				S.say(model, "RUOTE DI SCORTA!", cB, 0.6)
				for i = 1, 3 do
					S.fade(list[i].wheel, 0.3)
					S.fade(list[i].trail, 0.3)
				end
			end },
			{ 2.85, function()
				st.on = false
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			if not u.model then
				return
			end
			u.special = {
				every = 6,
				range = 22,
				pause = 2.9,
				next = G.now() + 0.4,
				fn = function(me, t)
					return wheels(me, t, rec)
				end,
			}
		end,
	}
end
