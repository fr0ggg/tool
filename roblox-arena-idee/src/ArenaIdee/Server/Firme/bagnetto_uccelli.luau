-- BAGNETTO PER UCCELLI (stella N, summon): lo stormo di uccellini becca tutti come sempre. Ogni tanto pero'
-- uno di loro ha caldo: "BAGNETTO!". Accanto al nemico spunta da terra la vaschetta di pietra piena
-- d'acqua, l'uccellino si posa sul bordo e si scrolla le ali, "FRRR!", schizzando tutti intorno (cerchio
-- d'avviso). Poi vola altissimo, "TUFFO!", e si butta a bomba nella vaschetta: "SPLASH!", un'ondata che
-- lancia in aria il nemico. L'uccellino riemerge tutto arruffato: "CHE FRESCHEZZA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STONE = Color3.fromRGB(190, 185, 175)
	local WATER = Color3.fromRGB(110, 190, 255)
	local VERT = CFrame.Angles(0, 0, math.pi / 2)

	local function bath(me, t, rec)
		if rec.bagnoBusy or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		rec.bagnoBusy = true
		local item = rec.item
		local k = S.mul(item)
		local cS = item.colors[2] or STONE
		local c = G.fxColor(item.fx, item.colors[1] or WATER)
		local M = G.pos(me)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(M, P)
		local Bp = P + d * 1.5
		local L = 3.2
		local ped = S.part({ shape = "Cylinder", size = Vector3.new(2.6, 1.1, 1.1), color = cS, mat = "Slate", life = L })
		local bowl = S.part({ shape = "Cylinder", size = Vector3.new(0.7, 4.2, 4.2), color = cS, mat = "Slate", life = L })
		local water = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 3.6, 3.6), color = WATER, mat = "Glass", transp = 0.25, life = L })
		local bird = S.model(item, { height = 1.4 })
		S.remove(bird, L)
		local st = { y = -3 }
		S.loop(function(dt, tt)
			if not ped.Parent then
				return false
			end
			ped.CFrame = CFrame.new(Bp + UP * (1.3 + st.y)) * VERT
			bowl.CFrame = CFrame.new(Bp + UP * (2.8 + st.y)) * VERT
			water.CFrame = CFrame.new(Bp + UP * (3.1 + st.y + math.sin(tt * 12) * 0.05)) * VERT
			return S.alive(rec)
		end, L)
		S.anim(0.35, function(a)
			st.y = -3 * (1 - S.ease.back(a))
		end)
		S.say(me.model, "BAGNETTO!", c, 0.7)
		S.warn(Bp, 5, 0.9, c)
		local rim = Bp - d * 2 + UP * 3.2
		S.fly(bird, M, rim, 0.5, 3)
		S.seq({
			{ 0.55, function()
				S.say(bird, "FRRR!", c, 0.4)
				S.spin(bird, 2, 0.3)
				S.show("glyphs", rim + UP, { tx = "~", c = WATER, n = 8, mode = "burst" })
			end },
			{ 0.9, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("props", Bp + UP * 3, { mode = "ball", c = WATER, c2 = Color3.new(1, 1, 1), n = 12, size = 0.35 })
				S.show("ring", Bp + UP * 0.5, { c = c, n = 2, r = 5 })
				S.hit(me, Bp, 5, 3 * k, { knock = 12, slow = 1.5, fx = item.fx, bag = rec })
			end },
			{ 1.0, function()
				if not bird.Parent then
					return
				end
				S.fly(bird, rim, Bp + UP * 13, 0.45, 2)
				S.say(Bp + UP * 15, "TUFFO!", c, 0.7)
				S.warn(Bp, 5.5, 0.95, c)
			end },
			{ 1.6, function()
				if bird.Parent then
					S.fly(bird, Bp + UP * 13, Bp + UP * 3, 0.35, 0, nil, 2)
				end
			end },
			{ 1.95, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("label", Bp + UP * 7, { tx = "SPLASH!", c = c, size = 1.4 })
				S.fx("geyser", { c = WATER, pos = Bp, r = 5 })
				S.show("props", Bp + UP * 4, { mode = "ball", c = WATER, n = 16, size = 0.45 })
				S.hit(me, Bp, 5.5, 8 * k, { knock = 26, up = 20, stun = 0.4, fx = item.fx, bag = rec })
			end },
			{ 2.25, function()
				if bird.Parent then
					S.place(bird, CFrame.new(Bp + UP * 3.2))
					S.say(bird, "CHE FRESCHEZZA!", c, 0.8)
					S.fly(bird, Bp + UP * 3.2, Bp + UP * 12 - d * 8, 0.8, 2, function()
						S.remove(bird)
					end)
				end
				S.anim(0.6, function(a)
					st.y = -3.5 * a
				end)
			end },
			{ 2.9, function()
				rec.bagnoBusy = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 32,
				pause = 0.6,
				next = G.now() + 0.6,
				fn = function(me, t)
					return bath(me, t, rec)
				end,
			}
		end,
	}
end
