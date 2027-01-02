-- BALLO DEL QUA QUA (stella O, aura): il balletto che stordisce chi ti sente resta. In piu' ti spuntano
-- due ALI gialle che sbattono a tempo, e sopra il nemico cala un BECCO giallo gigante che balla con te:
-- si apre e si chiude a ritmo, "QUA!" "QUA!" (ogni volta prima si accende il cerchio), e al gran finale
-- spalanca tutto e "QUAAAACK!": starnazza cosi' forte che il nemico vola via in una pioggia di piume.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(255, 220, 60)
	local ORANGE = Color3.fromRGB(255, 150, 40)
	local WHITE = Color3.fromRGB(250, 250, 245)

	local function dance(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cY = item.colors[1] or YELLOW
		local cW = item.colors[2] or WHITE
		local c = G.fxColor(item.fx, ORANGE)
		local L = 3.2
		local wings = {}
		for i = 1, 2 do
			wings[i] = S.part({ shape = "Wedge", size = Vector3.new(0.4, 2.6, 1.8), color = cY, mat = "SmoothPlastic", life = L })
		end
		local top = S.part({ shape = "Wedge", size = Vector3.new(3.2, 1.2, 3.6), color = ORANGE, life = L })
		local bot = S.part({ shape = "Wedge", size = Vector3.new(3, 0.9, 3.2), color = ORANGE, life = L })
		local nose = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = Color3.fromRGB(120, 60, 20), life = L })
		local P = S.ground(G.pos(e))
		local face = G.flatDir(P, G.pos(u))
		if face.Magnitude < 0.1 then
			face = Vector3.new(0, 0, 1)
		end
		local st = { y = 16, open = 0, on = true }
		S.loop(function(dt, t)
			if not (st.on and u.alive and u.root and top.Parent) then
				return false
			end
			-- ali che sbattono ai tuoi fianchi
			local cf = u.root.CFrame
			local flap = math.sin(t * 14) * 0.7
			wings[1].CFrame = cf * CFrame.new(-1.6, 0.6, 0.4) * CFrame.Angles(0, 0, 0.6 + flap)
			wings[2].CFrame = cf * CFrame.new(1.6, 0.6, 0.4) * CFrame.Angles(0, 0, -0.6 - flap)
			-- il becco gigante sopra il nemico, che dondola a tempo
			local base = CFrame.lookAt(P + UP * (6.5 + st.y), P + UP * (6.5 + st.y) + face) * CFrame.Angles(0, math.sin(t * 7) * 0.2, 0)
			top.CFrame = base * CFrame.Angles(-st.open, 0, 0) * CFrame.new(0, 0.6, -1.8) * CFrame.Angles(0, math.pi, 0)
			bot.CFrame = base * CFrame.Angles(st.open, 0, 0) * CFrame.new(0, -0.45, -1.6) * CFrame.Angles(math.pi, 0, 0)
			nose.CFrame = top.CFrame * CFrame.new(0.6, 0.3, 0.6)
			return t < L
		end, L)
		S.anim(0.35, function(a)
			st.y = 16 * (1 - S.ease.out(a))
		end)
		S.say(u.model, "BALLIAMO!", cY, 0.6)
		local function quack(at, word, big)
			G.after(at - 0.6, function()
				if not (u.alive and e.alive) then
					return
				end
				P = S.ground(G.pos(e))
				S.warn(P, big and 5 or 3.5, big and 0.8 or 0.6, c)
				S.anim(0.5, function(a)
					st.open = (big and 1.0 or 0.6) * a
				end)
			end, "qua qua avviso")
			G.after(big and at + 0.2 or at, function()
				if not u.alive then
					return
				end
				S.anim(0.12, function(a)
					st.open = (big and 1.0 or 0.6) * (1 - a)
				end)
				S.show("label", P + UP * 9, { tx = word, c = cY, size = big and 1.5 or 0.9 })
				if big then
					S.show("props", P + UP * 3, { mode = "wedge", c = cW, c2 = cY, n = 12 })
					S.show("ring", P + UP, { c = c, r = 7 })
					local _, list = S.hit(u, P, 5, 8 * k, { knock = 16, up = 14, stun = 0.6, fx = item.fx, bag = bag })
					for i = 1, #list do
						S.show("glyphs", list[i].u, { tx = "~", c = cW, n = 6, mode = "swirl" })
					end
				else
					S.hit(u, P, 3.5, 3 * k, { knock = 0, up = 10, fx = item.fx, bag = bag })
				end
			end, "qua qua")
		end
		quack(0.95, "QUA!")
		quack(1.6, "QUA!")
		quack(2.3, "QUAAAACK!", true)
		G.after(2.75, function()
			st.y = 0
			S.anim(0.4, function(a)
				st.y = a * 18
			end)
			S.say(u.model, "...QUA.", cY, 0.6)
			for i = 1, 2 do
				S.fade(wings[i], 0.4)
			end
		end, "qua qua fine")
		G.after(L, function()
			st.on = false
		end, "qua qua stop")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			dance(ps, item)
		end,
	}
end
