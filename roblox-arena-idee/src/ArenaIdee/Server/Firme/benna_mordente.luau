-- BENNA MORDENTE (stella T, trap): la benna che scende e non molla resta. In piu' sopra il nemico arriva
-- scorrendo una TRAVE GIALLA con appesa una benna a ganasce che ha due occhioni... e sbadiglia: apre e chiude
-- le ganasce a vuoto, "GNAM? GNAM?" (il cerchio e' l'avviso). Poi si cala, "CLONC!", e lo stringe tra le
-- ganasce tonde con un mucchio di sabbia: "NON MOLLO!". La benna dondola come un'altalena, "OOH... OOH...
-- OOOH!", sempre piu' forte, finche' al terzo giro le ganasce si spalancano da sole: "OPS!", e sabbia e nemico
-- partono lontano in una bella parabola.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(245, 195, 30)
	local RUST = Color3.fromRGB(160, 85, 45)
	local SAND = Color3.fromRGB(225, 195, 130)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local BLACK = Color3.fromRGB(20, 20, 20)

	local function go(rec, spot, u)
		local item = rec.item
		local k = S.mul(item)
		local cY = item.colors[1] or YELLOW
		local cR = item.colors[2] or RUST
		local c = G.fxColor(item.fx, cY)
		local e = S.enemy(u, 55)
		local P = S.ground(e and G.pos(e) or spot)
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		print("DBG", P, e and G.pos(e), G.pos(u))
		local L = 3.9
		local TOP = 15
		local beam = S.part({ size = Vector3.new(1.2, 1.2, 26), color = cY, mat = "Metal", life = L })
		local trolley = S.part({ size = Vector3.new(2, 1.2, 2), color = cR, mat = "Metal", life = L })
		local cable = S.part({ size = Vector3.new(0.2, 1, 0.2), color = BLACK, mat = "Metal", life = L })
		local hub = S.part({ size = Vector3.new(3, 1.6, 2.4), color = cY, mat = "Metal", life = L })
		local jaws, eyes, pupils = {}, {}, {}
		for i = 1, 2 do
			jaws[i] = S.part({ shape = "Cylinder", size = Vector3.new(2.6, 3, 3), color = cR, mat = "Metal", life = L })
			eyes[i] = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = WHITE, life = L })
			pupils[i] = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = BLACK, life = L })
		end
		-- slide = trave che arriva, y = altezza della benna, open = ganasce, rock = dondolo
		local st = { slide = 1, y = 9, open = 0.2, rock = 0 }
		local face = CFrame.lookAt(P, P + side)
		S.loop(function(dt, t)
			if not hub.Parent then
				return false
			end
			local off = side * st.slide * 22
			beam.CFrame = CFrame.lookAt(P + UP * TOP + off, P + UP * TOP + off + side)
			local Q = P + UP * (TOP - 1) + off
			trolley.CFrame = CFrame.new(Q)
			local drop = math.max(1, TOP - 1 - (st.y + 2))
			local swing = CFrame.new(Q) * face.Rotation * CFrame.Angles(st.rock, 0, 0)
			local hcf = swing * CFrame.new(0, -drop, 0)
			hub.CFrame = hcf
			cable.Size = Vector3.new(0.2, drop, 0.2)
			cable.CFrame = swing * CFrame.new(0, -drop / 2, 0)
			local blink = (math.sin(t * 3) > 0.97) and 0.15 or 0.8
			for i = 1, 2 do
				local sg = (i == 1) and -1 or 1
				jaws[i].CFrame = hcf * CFrame.new(0, -0.6, sg * 0.8) * CFrame.Angles(sg * st.open, 0, 0) * CFrame.new(0, -1.3, sg * 0.7)
				eyes[i].Size = Vector3.new(0.8, blink, 0.8)
				eyes[i].CFrame = hcf * CFrame.new(1.4, 0.3, sg * 0.55)
				pupils[i].CFrame = hcf * CFrame.new(1.75, 0.3, sg * 0.55)
			end
			return S.alive(rec)
		end, L)
		S.anim(0.4, function(a)
			st.slide = 1 - S.ease.out(a)
		end)
		S.seq({
			{ 0.45, function()
				S.say(hub, "GNAM? GNAM?", cY, 0.8)
				S.warn(P, 3.4, 1.0, c)
				S.anim(0.8, function(a)
					st.open = 0.2 + 0.9 * math.abs(math.sin(a * math.pi * 2))
				end)
			end },
			{ 1.25, function()
				S.anim(0.2, function(a)
					st.y = 9 - 8.6 * a * a
					st.open = 1.1
				end)
			end },
			{ 1.45, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.anim(0.08, function(a)
					st.open = 1.1 * (1 - a)
				end)
				S.show("label", P + UP * 6, { tx = "CLONC!", c = cR, size = 1.2 })
				S.fx("thud", { pos = P, r = 3 })
				local _, list = S.hit(u, P, 3.4, 6 * k, { knock = 0, stun = 1.6, fx = item.fx, bag = rec })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "grab", 1.5, 1, u)
				end
				S.say(hub, "NON MOLLO!", cY, 0.6)
			end },
			{ 1.75, function()
				S.warn(P, 4, 1.15, c)
				S.anim(1.1, function(a)
					st.rock = math.sin(a * math.pi * 3) * (0.05 + 0.13 * a)
					st.y = 0.4 + 0.6 * a
				end)
			end },
			{ 1.8, function()
				S.say(P + UP * 7, "OOH...", cY, 0.35)
			end },
			{ 2.15, function()
				S.say(P + UP * 7.5, "OOH...", cY, 0.35)
			end },
			{ 2.5, function()
				S.say(P + UP * 8, "OOOH!", cY, 0.4)
			end },
			{ 2.9, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.anim(0.12, function(a)
					st.open = 1.3 * a
				end)
				S.show("label", P + UP * 7, { tx = "OPS!", c = cY, size = 1.3 })
				S.show("props", P + UP * 2, { c = SAND, c2 = cR, mode = "cube", n = 12, r = 5 })
				S.fx("poof", { c = SAND, pos = P + UP, r = 4 })
				S.hit(u, P + side * 3, 4.5, 9 * k, { knock = 45, up = 24, fx = item.fx, bag = rec })
			end },
			{ 3.2, function()
				S.anim(0.5, function(a)
					st.y = 1 + 10 * a
					st.rock = st.rock * (1 - a)
				end, function()
					S.anim(0.3, function(a)
						st.slide = -a
					end)
				end)
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.3
			rec.expires = G.now() + 4.3
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			pcall(S.base, u, rec.item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if S.alive(rec) and u.alive and u.root then
					go(rec, spot, u)
				end
			end, "benna_mordente")
		end,
	}
end
