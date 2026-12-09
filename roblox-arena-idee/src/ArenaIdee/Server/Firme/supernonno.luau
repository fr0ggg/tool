-- SUPERNONNO (stella K, summon): il nonno eroe, lento col bastone, tira pugni come sempre. Ogni tanto si
-- rimbocca la manica, "AI MIEI TEMPI...": attorno al nemico compare la cornice di una VECCHIA FOTO color
-- seppia (il cerchio a terra avvisa) mentre il nonno fa girare il braccio come un mulino, sempre piu'
-- veloce. Poi scatta come in quella foto di tanti anni fa: "PUGNO DEI BEI TEMPI!", la cornice va in pezzi
-- con un "SBAM!" e il nemico vola via. Il nonno alza il pollice: "ANCORA IN FORMA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(120, 80, 45)
	local SEPIA = Color3.fromRGB(190, 150, 100)
	local GOLD = Color3.fromRGB(255, 210, 90)

	local function punch(me, t, rec)
		if me.nBusy or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(220, 50, 50))
		me.nBusy = true
		S.hold(me, 3)
		S.say(me.model, "AI MIEI TEMPI...", GOLD, 0.9)
		-- il braccio fa il mulino, sempre piu' veloce
		local spins = { 0, 0.3, 0.55, 0.75, 0.9, 1.02, 1.12, 1.2 }
		for i = 1, #spins do
			G.after(spins[i], function()
				if me.alive and me.model then
					S.pose(me.model, "ArmR", CFrame.Angles(-i * 1.6, 0, 0), 0.12)
				end
			end, "supernonno mulino")
		end
		local P = S.ground(G.pos(t))
		local d = G.flatDir(me.pos, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local right = Vector3.new(-d.Z, 0, d.X)
		local W, H = 7, 7.5
		local bars = {}
		local spec = {
			{ Vector3.new(W, 0.6, 0.5), UP * H },
			{ Vector3.new(W, 0.6, 0.5), UP * 0.3 },
			{ Vector3.new(0.6, H, 0.5), right * (W / 2) + UP * (H / 2) },
			{ Vector3.new(0.6, H, 0.5), right * (-W / 2) + UP * (H / 2) },
		}
		for i = 1, 4 do
			bars[i] = S.part({ size = spec[i][1], color = WOOD, mat = "Wood", life = 3, cf = S.face(P + spec[i][2] - d * 1.5, d) })
		end
		local glass = S.part({ size = Vector3.new(W - 0.6, H - 0.6, 0.1), color = SEPIA, transp = 0.65, life = 2.4, cf = S.face(P + UP * (H / 2) - d * 1.5, d) })
		S.show("label", P + UP * (H + 2), { tx = "FOTO RICORDO", c = SEPIA, size = 0.8 })
		S.warn(P, 4, 1.25, c)
		S.seq({
			{ 0.6, function()
				if S.alive(rec) then
					S.show("glyphs", P + UP * 4, { tx = "*", c = SEPIA, n = 5 })
				end
			end },
			-- lo scatto
			{ 1.25, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local from = me.pos
				local to = P - d * 3
				to = Vector3.new(to.X, from.Y, to.Z)
				S.anim(0.18, function(a)
					if me.alive then
						me.pos = from:Lerp(to, a)
						me.facing = d
					end
				end)
				S.pose(me.model, "ArmR", CFrame.Angles(-math.pi / 2, 0, 0), 0.1)
				S.say(me.model, "PUGNO DEI BEI TEMPI!", GOLD, 0.9)
			end },
			{ 1.45, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 6, { tx = "SBAM!", c = c, size = 1.4 })
				S.show("flash", P, { c = SEPIA, r = 20 })
				S.shake(P, 1)
				S.hit(me, P - d * 2, 4.5, 11 * k, { knock = 55, up = 14, fx = item.fx, bag = rec })
				S.remove(glass)
				for i = 1, 4 do
					local b = bars[i]
					if b.Parent then
						local off = Vector3.new(math.random(-6, 6), 0, math.random(-6, 6)) + d * 6
						S.fly(b, b.Position, S.ground(b.Position + off) + UP * 0.3, 0.6, 4, function()
							S.fade(b, 0.4)
						end, 2)
					end
				end
				S.show("props", P + UP * 3, { mode = "wedge", c = SEPIA, c2 = WOOD, n = 8, size = 0.6 })
			end },
			{ 2.2, function()
				if me.alive and me.model then
					S.pose(me.model, "ArmR", CFrame.Angles(-2.6, 0, 0), 0.2)
					S.say(me.model, "ANCORA IN FORMA!", GOLD, 0.9)
					S.show("sparkle", me.pos + UP * 4, { c = GOLD, n = 6 })
				end
			end },
			{ 3, function()
				me.nBusy = nil
				if me.alive and me.model then
					S.pose(me.model, "ArmR", CFrame.new(), 0.2)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 26,
				pause = 3,
				next = G.now() + 0.5,
				fn = function(me, t)
					return punch(me, t, rec)
				end,
			}
		end,
	}
end
