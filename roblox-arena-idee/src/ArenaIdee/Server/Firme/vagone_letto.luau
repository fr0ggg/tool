-- VAGONE LETTO (stella R, mount): il treno della notte che addormenta chi travolge resta. Ogni tanto si ferma,
-- "CUCCETTA PRONTA!", e dietro al nemico spunta da terra una parete blu con la CUCCETTA ribaltabile chiusa,
-- materasso, cuscino e coperta a righe. Scricchiola ("CRIIIC...", il cerchio e' l'avviso) e "CLAC!": si
-- ribalta giu' su di lui e lo rimbocca, "BUONANOTTE!". Poi "DRIIIN! SVEGLIA!": scatta su e lo sbalza in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 245, 250)
	local LAMP = Color3.fromRGB(255, 220, 120)
	local HALF = 3.2

	local function berth(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cN = item.colors[1] or Color3.fromRGB(30, 40, 90)
		local cO = item.colors[2] or Color3.fromRGB(220, 180, 60)
		local c = G.fxColor(item.fx, Color3.fromRGB(170, 140, 255))
		S.hold(me, 3)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(me.pos, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, 1)
		end
		-- la cerniera e' dietro al nemico: ribaltandosi verso il treno la cuccetta lo copre tutto
		local hinge = P + d * HALF
		local L = 3.1
		local board = S.part({ size = Vector3.new(5, HALF * 2, 0.5), color = cN, mat = "Wood", life = L })
		local mattress = S.part({ size = Vector3.new(4.5, HALF * 2 - 0.4, 0.6), color = WHITE, mat = "Fabric", life = L })
		local pillow = S.part({ size = Vector3.new(3, 1.2, 0.6), color = WHITE, mat = "Fabric", life = L })
		local blanket = S.part({ size = Vector3.new(4.7, 3.4, 0.3), color = cO, mat = "Fabric", life = L })
		local lamp = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = LAMP, neon = true, life = L })
		local st = { rise = -HALF * 2 - 1, ang = 0 }
		S.loop(function(dt, tt)
			if not board.Parent then
				return false
			end
			local F = S.face(hinge + UP * st.rise, -d) * CFrame.Angles(-st.ang, 0, 0)
			board.CFrame = F * CFrame.new(0, HALF, 0)
			mattress.CFrame = F * CFrame.new(0, HALF, -0.5)
			pillow.CFrame = F * CFrame.new(0, HALF * 2 - 1, -1)
			blanket.CFrame = F * CFrame.new(0, HALF - 1, -0.9)
			lamp.CFrame = F * CFrame.new(0, HALF * 2 + 0.5, 0.3)
			lamp.Transparency = (math.floor(tt * 6) % 2 == 0) and 0 or 0.6
			return S.alive(rec) and me.alive
		end, L)
		S.anim(0.35, function(a)
			st.rise = (-HALF * 2 - 1) * (1 - S.ease.out(a))
		end)
		S.say(model, "CUCCETTA PRONTA!", cO, 0.8)
		S.warn(P, 3.8, 1.05, c)
		S.seq({
			{ 0.45, function()
				S.show("label", hinge + UP * (HALF * 2 + 2), { tx = "CRIIIC...", c = cO, size = 0.7 })
				S.anim(0.55, function(a)
					st.ang = math.sin(a * math.pi * 3) * 0.12 * a
				end)
			end },
			{ 1.0, function()
				S.anim(0.2, function(a)
					st.ang = (math.pi / 2) * a * a
				end)
			end },
			{ 1.2, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("label", P + UP * 5, { tx = "CLAC!", c = cN, size = 1.2 })
				S.shake(P, 0.3)
				S.hit(me, P, 3.8, 10 * k, { knock = 4, stun = 0.4, fx = item.fx, bag = rec })
			end },
			{ 1.45, function()
				S.show("bubble", P + UP * 5, { tx = "BUONANOTTE!", c = cO })
				S.show("glyphs", P + UP * 2, { tx = "Zz", c = c, n = 8, mode = "rise" })
			end },
			{ 1.85, function()
				S.warn(P, 3.8, 0.65, c)
				S.show("label", hinge + UP * 3, { tx = "DRIIIN!", c = LAMP, size = 0.9 })
			end },
			{ 2.5, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.anim(0.15, function(a)
					st.ang = (math.pi / 2) * (1 - a)
				end)
				S.show("label", P + UP * 6, { tx = "SVEGLIA!", c = cO, size = 1.2 })
				S.hit(me, P, 3.8, 5 * k, { knock = 10, up = 18, bag = rec })
			end },
			{ 2.7, function()
				for _, p in ipairs({ board, mattress, pillow, blanket, lamp }) do
					S.fade(p, 0.35)
				end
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
				every = 7,
				range = 30,
				pause = 3,
				next = G.now() + 0.4,
				fn = function(me, t)
					return berth(me, t, rec)
				end,
			}
		end,
	}
end
