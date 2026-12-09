-- SVEGLIA CHE SCAPPA (stella M, summon): le due sveglie corrono dai nemici e scoppiano suonando come sempre.
-- Ma la prima, appena vede il nemico, si ferma e trilla "DRIN DRIN?": sopra di lui scende un enorme
-- pulsante rosso RIMANDA (il cerchio e' l'avviso) che gli schiaccia la testa, "CLIC! RIMANDATA!", e lo fa
-- addormentare. Un attimo dopo la sveglia si ricorda: "E' TARDISSIMO!", le campane impazziscono e
-- "DRIIIIIN!!!": l'onda del trillo lo sveglia di soprassalto sbalzandolo via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(225, 45, 45)
	local SILVER = Color3.fromRGB(200, 205, 215)
	local GOLD = Color3.fromRGB(245, 205, 70)
	local VERT = CFrame.Angles(0, 0, math.pi / 2)

	local function snooze(me, t, rec)
		if rec.snBusy or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		rec.snBusy = true
		local item = rec.item
		local k = S.mul(item)
		local cR = item.colors[1] or RED
		local cS = item.colors[2] or SILVER
		local c = G.fxColor(item.fx, GOLD)
		local P = S.ground(G.pos(t))
		local L = 2.7
		S.hold(me, 2.5)
		-- le due campane in testa alla sveglia
		local bells = {}
		for i = 1, 2 do
			bells[i] = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = GOLD, mat = "Metal", life = L })
		end
		local hammer = S.part({ size = Vector3.new(0.3, 1.2, 0.3), color = cS, mat = "Metal", life = L })
		local st = { shake = 0.2 }
		S.loop(function(dt, tt)
			if not (bells[1].Parent and me.model and me.model.Parent) then
				return false
			end
			local top = G.pos(me) + UP * 3.4
			local j = math.sin(tt * 60) * st.shake
			bells[1].CFrame = CFrame.new(top + Vector3.new(-0.9 + j * 0.3, 0, 0))
			bells[2].CFrame = CFrame.new(top + Vector3.new(0.9 - j * 0.3, 0, 0))
			hammer.CFrame = CFrame.new(top + UP * 0.2) * CFrame.Angles(0, 0, j * 2)
			return S.alive(rec)
		end, L)
		-- il pulsante gigante RIMANDA
		local cap = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 5, 5), color = cR, life = L, cf = CFrame.new(P + UP * 16) * VERT })
		local ring = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 6.2, 6.2), color = cS, mat = "Metal", life = L, cf = CFrame.new(P + UP * 16.8) * VERT })
		local st2 = { h = 16 }
		S.loop(function()
			if not cap.Parent then
				return false
			end
			cap.CFrame = CFrame.new(P + UP * st2.h) * VERT
			ring.CFrame = CFrame.new(P + UP * (st2.h + 0.8)) * VERT
			return S.alive(rec)
		end, L)
		S.say(me.model, "DRIN DRIN?", c, 0.6)
		S.anim(0.4, function(a)
			st2.h = 16 - 9 * S.ease.out(a)
		end)
		S.seq({
			{ 0.3, function()
				S.warn(P, 4, 0.75, cR)
				S.say(P + UP * 10, "RIMANDA", cR, 0.7)
			end },
			{ 0.95, function()
				S.anim(0.1, function(a)
					st2.h = 7 - 6 * a
				end)
			end },
			{ 1.05, function()
				if not S.alive(rec) then
					return
				end
				S.show("label", P + UP * 6, { tx = "CLIC! RIMANDATA!", c = cR, size = 1 })
				S.fx("thud", { pos = P, r = 3 })
				local _, list = S.hit(me, P, 4, 5 * k, { knock = 0, fx = item.fx, bag = rec })
				for i = 1, #list do
					S.status(list[i].u, "sleep", 1)
					S.show("glyphs", list[i].u.model, { tx = "Z", c = Color3.new(1, 1, 1), n = 4 })
				end
			end },
			{ 1.3, function()
				S.anim(0.3, function(a)
					st2.h = 1 + 12 * a
				end)
				S.fade(cap, 0.35)
				S.fade(ring, 0.35)
			end },
			{ 1.5, function()
				if t.alive then
					P = S.ground(G.pos(t))
				end
				S.say(me.model, "E' TARDISSIMO!", cR, 0.7)
				S.warn(P, 5, 0.65, c)
				st.shake = 1
			end },
			{ 2.15, function()
				if not S.alive(rec) then
					return
				end
				S.show("label", P + UP * 7, { tx = "DRIIIIIN!!!", c = c, size = 1.4 })
				S.show("ring", G.pos(me) + UP * 2, { c = c, r = 4 })
				S.show("ring", P + UP, { c = c, r = 6 })
				S.shake(P, 0.5)
				S.hit(me, P, 5, 8 * k, { knock = 18, up = 6, fx = item.fx, bag = rec })
			end },
			{ 2.4, function()
				st.shake = 0.1
				S.fade(bells[1], 0.3)
				S.fade(bells[2], 0.3)
				S.fade(hammer, 0.3)
				rec.snBusy = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			rec.snN = (rec.snN or 0) + 1
			if rec.snN ~= 1 then
				return
			end
			u.special = {
				every = 7,
				range = 40,
				pause = 2.4,
				next = G.now() + 0.25,
				fn = function(me, t)
					return snooze(me, t, rec)
				end,
			}
		end,
	}
end
