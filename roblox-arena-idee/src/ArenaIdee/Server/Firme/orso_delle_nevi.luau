-- ORSO DELLE NEVI (stella M, summon): l'orsone di neve si prende i colpi al posto tuo, come sempre. Ogni
-- tanto pero' gli brontola la pancia, "HO FAME...", e va a PESCA SUL GHIACCIO: batte la zampa e sotto il
-- nemico si apre un buco nel ghiaccio che fa "BLUB BLUB" (il cerchio e' l'avviso). Ne salta fuori un
-- pescione che lo lancia in aria, "SPLASH!", poi gli ricade addosso di pancia, "SCIAF!", e vola dritto in
-- bocca all'orso: "GNAM!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local HOLE = Color3.fromRGB(20, 60, 110)
	local ICE = Color3.fromRGB(200, 235, 255)
	local FISH = Color3.fromRGB(255, 140, 70)

	local function fish(me, t, rec)
		if rec.pescaBusy or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		rec.pescaBusy = true
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or ICE)
		local P = S.ground(G.pos(t))
		local L = 2.8
		S.hold(me, 2.4)
		S.say(me.model, "HO FAME...", Color3.new(1, 1, 1), 0.7)
		S.fx("thud", { pos = S.ground(G.pos(me)), r = 2 })
		local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 5, 5), color = item.colors[1] or ICE, mat = "Ice", life = L,
			cf = CFrame.new(P + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2) })
		local hole = S.part({ shape = "Cylinder", size = Vector3.new(0.35, 3.8, 3.8), color = HOLE, mat = "Glass", life = L,
			cf = CFrame.new(P + UP * 0.12) * CFrame.Angles(0, 0, math.pi / 2) })
		local body = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.4, 2.8), color = FISH, mat = "SmoothPlastic", transp = 1, life = L })
		local tail = S.part({ shape = "Wedge", size = Vector3.new(0.2, 1.4, 1.2), color = FISH, transp = 1, life = L })
		local fin = S.part({ shape = "Wedge", size = Vector3.new(0.2, 0.8, 1), color = Color3.fromRGB(255, 200, 90), transp = 1, life = L })
		-- h = altezza del pesce, pitch = il pesce che si gira, wag = colpi di coda
		local st = { h = -2, pitch = -1.4, on = false }
		local d = G.flatDir(G.pos(me), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		S.loop(function(dt, tt)
			if not body.Parent or not st.on then
				return body.Parent ~= nil and S.alive(rec)
			end
			local cf = CFrame.lookAt(P + UP * st.h, P + UP * st.h + d) * CFrame.Angles(st.pitch, 0, 0)
			body.CFrame = cf
			tail.CFrame = cf * CFrame.new(0, 0, 1.8) * CFrame.Angles(0, math.sin(tt * 18) * 0.5, 0)
			fin.CFrame = cf * CFrame.new(0, 0.9, 0.1)
			return S.alive(rec)
		end, L)
		S.warn(P, 3.2, 0.9, c)
		S.show("glyphs", P + UP, { tx = "o", c = ICE, n = 6, mode = "rise" })
		S.say(P + UP * 4, "BLUB BLUB...", ICE, 0.7)
		S.seq({
			{ 0.9, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				st.on = true
				body.Transparency = 0
				tail.Transparency = 0
				fin.Transparency = 0
				S.show("label", P + UP * 6, { tx = "SPLASH!", c = ICE, size = 1.1 })
				S.fx("geyser", { c = HOLE, pos = P, r = 2.5 })
				S.hit(me, P, 3.2, 4 * k, { knock = 2, up = 14, fx = item.fx, bag = rec })
				S.anim(0.45, function(a)
					st.h = -2 + 11 * S.ease.out(a)
					st.pitch = -1.4 + 1.4 * a
				end)
				S.warn(P, 3.5, 0.75, c)
			end },
			{ 1.4, function()
				if not S.alive(rec) then
					return
				end
				S.anim(0.25, function(a)
					st.h = 9 - 8 * a * a
					st.pitch = 1.4 * a
				end)
			end },
			{ 1.65, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("label", P + UP * 6, { tx = "SCIAF!", c = FISH, size = 1.3 })
				S.show("props", P + UP, { c = ICE, n = 8, mode = "cube", dur = 0.6 })
				S.hit(me, P, 3.5, 7 * k, { knock = 20, stun = 0.5, slow = 1.5, fx = item.fx, bag = rec })
			end },
			{ 1.9, function()
				st.on = false
				local mouth = (me.model and me.model.Parent) and G.pos(me) + UP * 2 or P
				for _, p in ipairs({ body, tail, fin }) do
					S.fly(p, p.Position, mouth, 0.4, 5, function()
						p.Transparency = 1
					end)
				end
			end },
			{ 2.3, function()
				if me.model and me.model.Parent then
					S.say(me.model, "GNAM!", FISH, 0.6)
				end
				S.fade(hole, 0.4)
				S.fade(rim, 0.4)
			end },
			{ 2.6, function()
				rec.pescaBusy = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 32,
				pause = 2.4,
				next = G.now() + 0.6,
				fn = function(me, t)
					return fish(me, t, rec)
				end,
			}
		end,
	}
end
