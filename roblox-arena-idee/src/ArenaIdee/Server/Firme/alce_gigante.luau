-- ALCE GIGANTE (stella R, mount): salti in groppa al megacero e atterri sui nemici, come sempre. Ogni tanto
-- pero' l'alce si pianta e tra le due punte dei palchi enormi si tende una LIANA elastica: e' una fionda!
-- Ci carica una pigna gigante e indietreggia, "TIRA... TIRAAA!" (il cerchio sotto il nemico e' l'avviso),
-- poi molla: la pigna vola ad arco e cade sul nemico, "TOC!", spargendo semi. Ma la liana torna indietro
-- di scatto e schiocca sul muso dell'alce: "BOING! AHIA, IL NASO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local VINE = Color3.fromRGB(80, 140, 60)
	local CONE = Color3.fromRGB(140, 90, 45)

	local function sling(me, t, rec)
		local model = me.model
		if rec.fiondaBusy or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		rec.fiondaBusy = true
		local item = rec.item
		local k = S.mul(item)
		local cA = item.colors[3] or Color3.fromRGB(235, 225, 200)
		local c = G.fxColor(item.fx, Color3.fromRGB(200, 150, 70))
		S.hold(me, 2.6)
		local h = S.height(model)
		local A = S.ground(G.pos(me))
		local P = S.ground(G.pos(t))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 2.6
		local head = A + d * (h * 0.55) + UP * (h * 0.95)
		local tipL = head + side * 2.8 + UP * 1.4
		local tipR = head - side * 2.8 + UP * 1.4
		local v1 = S.part({ size = Vector3.new(0.3, 0.3, 1), color = VINE, mat = "Grass", life = L })
		local v2 = S.part({ size = Vector3.new(0.3, 0.3, 1), color = VINE, mat = "Grass", life = L })
		local knotL = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = cA, life = L, cf = CFrame.new(tipL) })
		local knotR = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = cA, life = L, cf = CFrame.new(tipR) })
		local cone = S.part({ shape = "Ball", size = Vector3.new(1.8, 2.4, 1.8), color = CONE, mat = "Wood", life = L })
		local tuft = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.6, 0.9), color = VINE, life = L })
		-- pull: 0 = liana dritta, > 0 tirata indietro, < 0 schiocca in avanti
		local st = { pull = 0, loaded = true }
		local function seg(part, a, b)
			local v = b - a
			part.Size = Vector3.new(0.3, 0.3, math.max(0.2, v.Magnitude))
			part.CFrame = CFrame.lookAt((a + b) / 2, b)
		end
		S.loop(function()
			if not v1.Parent then
				return false
			end
			local mid = head + UP * 1.4 - d * st.pull
			seg(v1, tipL, mid)
			seg(v2, tipR, mid)
			if st.loaded and cone.Parent then
				cone.CFrame = CFrame.lookAt(mid, mid + d)
				tuft.CFrame = cone.CFrame * CFrame.new(0, 1.2, 0)
			end
			return S.alive(rec)
		end, L)
		S.say(model, "FIONDA DI CORNA!", cA, 0.7)
		S.anim(0.8, function(a)
			st.pull = 3.5 * S.ease.out(a)
		end)
		S.warn(P, 4, 1.4, c)
		S.seq({
			{ 0.35, function()
				S.say(head + UP * 4, "TIRA... TIRAAA!", VINE, 0.6)
			end },
			{ 0.9, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				st.loaded = false
				local from = cone.Position
				S.fly(cone, from, P + UP * 1.2, 0.5, 7, nil, 2)
				S.fly(tuft, tuft.Position, P + UP * 2.4, 0.5, 7)
				S.show("label", head + UP * 3, { tx = "FIUUU!", c = cA, size = 0.9 })
				-- la liana schiocca in avanti e torna sul muso
				S.anim(0.25, function(a)
					st.pull = 3.5 - 6 * S.ease.out(a)
				end, function()
					S.anim(0.2, function(a)
						st.pull = -2.5 + 3.5 * a
					end)
				end)
			end },
			{ 1.2, function()
				S.say(model, "BOING! AHIA, IL NASO!", Color3.fromRGB(255, 120, 120), 0.8)
				S.show("glyphs", head, { tx = "*", c = Color3.fromRGB(255, 230, 90), n = 5, mode = "orbit" })
			end },
			{ 1.4, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("label", P + UP * 6, { tx = "TOC!", c = CONE, size = 1.3 })
				S.show("props", P + UP, { c = Color3.fromRGB(200, 160, 90), n = 10, mode = "ball", dur = 0.6 })
				S.fx("thud", { pos = P, r = 3 })
				S.hit(me, P, 4, 10 * k, { knock = 16, up = 8, stun = 0.4, fx = item.fx, bag = rec })
				S.fade(cone, 0.4)
				S.fade(tuft, 0.4)
			end },
			{ 2.0, function()
				S.fade(v1, 0.3)
				S.fade(v2, 0.3)
				S.fade(knotL, 0.3)
				S.fade(knotR, 0.3)
			end },
			{ 2.6, function()
				rec.fiondaBusy = nil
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
				range = 30,
				pause = 2.6,
				next = G.now() + 0.5,
				fn = function(me, t)
					return sling(me, t, rec)
				end,
			}
		end,
	}
end
