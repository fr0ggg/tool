-- CAVALLO MECCANICO (stella R, mount): il destriero a ingranaggi che galoppa sbuffando vapore resta. Ogni tanto
-- pero' accanto a lui spunta una grossa LEVA DEL CAMBIO d'ottone: "CLACK! MARCIA 1!", "MARCIA 2!", "MARCIA 3!".
-- A ogni scatto il cavallo galoppa sul posto sempre piu' veloce, sbuffa vapore dalle narici e alza la polvere,
-- mentre verso il nemico si accende la corsia di cerchi (l'avviso). Poi "TUTTO VAPORE!": schizza via cosi'
-- veloce che lascia dietro tre copie di se' trasparenti e travolge chi c'e' sulla corsia. "ZOOOM!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BRASS = Color3.fromRGB(205, 160, 70)
	local STEAM = Color3.fromRGB(240, 240, 240)

	local function shift(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cB = item.colors[1] or BRASS
		local c = G.fxColor(item.fx, BRASS)
		S.hold(me, 3.2)
		local A = me.pos
		local P = S.ground(G.pos(t))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		me.facing = d
		local side = Vector3.new(-d.Z, 0, d.X)
		local h = S.height(model)
		local L = S.ground(A + side * (h * 0.9 + 1.5))
		local stick = S.part({ size = Vector3.new(0.35, 3, 0.35), color = Color3.fromRGB(60, 60, 65), mat = "Metal", life = 3 })
		local knob = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = cB, mat = "Metal", life = 3 })
		local st = { tilt = -0.5 }
		S.loop(function(dt, tt)
			if not (stick.Parent and S.alive(rec)) then
				return false
			end
			local cf = S.face(L, d) * CFrame.Angles(st.tilt, 0, 0)
			stick.CFrame = cf * CFrame.new(0, 1.5, 0)
			knob.CFrame = cf * CFrame.new(0, 3.1, 0)
			return tt < 3
		end, 3)
		local gears = { "CLACK! MARCIA 1!", "MARCIA 2!", "MARCIA 3!" }
		for i = 1, 3 do
			G.after((i - 1) * 0.4, function()
				if not (me.alive and model.Parent and S.alive(rec)) then
					return
				end
				S.anim(0.12, function(a)
					st.tilt = -0.5 + (i / 3) * a + (i - 1) / 3
				end)
				S.show("label", knob.Position + UP * 2, { tx = gears[i], c = cB, size = 0.8 + i * 0.1 })
				S.show("smoke", me.pos + d * (h * 0.8) + UP * (h * 0.6), { c = STEAM, n = 2 + i })
				S.show("ring", me.pos + UP * 0.3, { c = Color3.fromRGB(190, 170, 130), r = 2 + i, n = 1 })
				for j = 0, 3 do
					G.after(j * 0.1, function()
						if model.Parent then
							local up = (j % 2 == 0) and -0.7 or 0.4
							S.pose(model, "LegFL", CFrame.Angles(up, 0, 0), 0.08)
							S.pose(model, "LegFR", CFrame.Angles(-up, 0, 0), 0.08)
						end
					end, "cavallo_meccanico zampe")
				end
			end, "cavallo_meccanico marcia")
		end
		local B = S.ground(P + d * 6)
		S.seq({
			{ 0.85, function()
				if t.alive then
					local np = S.ground(G.pos(t))
					if (np - A):Dot(d) > 2 then
						P = np
						B = S.ground(P + d * 6)
					end
				end
				for i = 1, 4 do
					S.warn(A:Lerp(B, i / 4), 3, 0.85, c)
				end
			end },
			{ 1.7, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", me.pos + UP * (h + 4), { tx = "TUTTO VAPORE!", c = cB, size = 1.2 })
				S.pose(model, "LegFL", CFrame.new(), 0.1)
				S.pose(model, "LegFR", CFrame.new(), 0.1)
				local seen = {}
				local last = me.pos + UP * 1.5
				local ghosts = 0
				local from = me.pos
				S.anim(0.3, function(a)
					if not me.alive then
						return
					end
					me.pos = S.ground(from:Lerp(B, a))
					local now = me.pos + UP * 1.5
					S.sweep(me, last, now, 3, 10 * k, { knock = 16, up = 6, fx = item.fx, bag = rec }, seen)
					last = now
					while ghosts < math.floor(a * 3) do
						ghosts = ghosts + 1
						local g = S.part({ size = Vector3.new(h * 0.5, h * 0.8, h * 1.1), color = cB, transp = 0.6, neon = true, life = 0.7, cf = S.face(me.pos + UP * (h * 0.45), d) })
						S.fade(g, 0.6)
					end
				end, function()
					S.show("label", B + UP * 5, { tx = "ZOOOM!", c = cB, size = 1.3 })
					S.show("smoke", B, { c = STEAM, n = 6 })
				end)
			end },
			{ 2.2, function()
				S.anim(0.2, function(a)
					st.tilt = 0.5 - a
				end)
				if me.alive and model.Parent then
					S.say(model, "HIII-PSSS!", STEAM, 0.6)
				end
			end },
			{ 2.6, function()
				S.fade(stick, 0.3)
				S.fade(knob, 0.3)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			if not u.model then
				return
			end
			u.special = { every = 7, range = 34, pause = 3.2, next = G.now() + 0.4, fn = function(me, t)
				return shift(me, t, rec)
			end }
		end,
	}
end
