-- PARTITA SALVATA (stella M, shield): la bolla del salvataggio automatico ti protegge come sempre. In piu'
-- "SALVA CON NOME...": una CARTELLA GIALLA gigante vola dal nemico e si apre per terra sotto i suoi piedi
-- (il cerchio e' l'avviso), con l'etichetta "SCONFITTO_01". "CLAP!": si chiude come un libro con lui
-- dentro, "SALVATO!", e da sopra escono i numerini dei dati; poi si riapre di scatto e lo sputa in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FOLDER = Color3.fromRGB(250, 205, 70)
	local PAPER = Color3.fromRGB(245, 245, 238)

	local function save(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cB = item.colors[1] or Color3.fromRGB(60, 120, 230)
		local c = G.fxColor(item.fx, cB)
		local e = S.enemy(u, 55)
		local O = S.ground(G.pos(u))
		local P = S.ground(e and G.pos(e) or (O + S.dir(u, ps.aim) * 14))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local W, D, R, L = 7, 4.5, 4.2, 3.4
		local A = S.part({ size = Vector3.new(W, 0.3, D), color = FOLDER, life = L })
		local B = S.part({ size = Vector3.new(W, 0.3, D), color = FOLDER, life = L })
		local tab = S.part({ size = Vector3.new(2.2, 0.3, 0.8), color = FOLDER, life = L })
		local label = S.part({ size = Vector3.new(3.2, 0.05, 1.2), color = PAPER, life = L })
		-- ang: 0 = aperta per terra, 1 = chiusa in piedi
		local st = { pos = O + UP * 3, ang = 1 }
		local function panel(p, o, extra)
			local th = st.ang * math.pi / 2
			local v = o * math.cos(th) + UP * math.sin(th)
			local n = UP * math.cos(th) - o * math.sin(th)
			local base = st.pos + UP * 0.2 + o * 0.35
			local ctr = base + v * (extra or D / 2) + n * 0.15
			return CFrame.lookAt(ctr, ctr + v, n), ctr, n
		end
		S.loop(function()
			if not A.Parent then
				return false
			end
			A.CFrame = panel(A, -d)
			B.CFrame = panel(B, d)
			tab.CFrame = panel(tab, d, D + 0.35) * CFrame.new(W * 0.25, 0, 0)
			local cf = panel(label, -d)
			label.CFrame = cf * CFrame.new(0, 0.18, 0)
			return true
		end, L)
		S.say(u.model, "SALVA CON NOME...", cB, 0.8)
		S.warn(P, R, 1.1, c)
		S.anim(0.45, function(a)
			st.pos = (O + UP * 3):Lerp(P, a) + UP * (6 * a * (1 - a))
		end, function()
			st.pos = P
			S.fx("thud", { pos = P, r = 3 })
			S.anim(0.25, function(a)
				st.ang = 1 - S.ease.out(a)
			end)
			S.say(label, "SCONFITTO_01", cB, 0.7)
		end)
		S.seq({
			{ 1.1, function()
				S.anim(0.12, function(a)
					st.ang = a
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "CLAP!", c = FOLDER, size = 1.2 })
					S.shake(P, 0.6)
					S.hit(u, P, R, 9 * k, { knock = 4, stun = 0.8, fx = item.fx, bag = bag })
				end)
			end },
			{ 1.4, function()
				S.show("glyphs", P + UP * 5, { tx = "01", c = c, n = 8, mode = "rise" })
				S.say(P + UP * 6, "SALVATO!", c, 0.8)
				S.warn(P, R + 0.5, 0.65, c)
			end },
			{ 2.05, function()
				S.anim(0.15, function(a)
					st.ang = 1 - 1.1 * a
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "FILE APERTO!", c = cB, size = 1.1 })
					S.show("props", P + UP * 2, { mode = "cube", c = PAPER, n = 8, size = 0.5 })
					S.hit(u, P, R + 0.5, 6 * k, { knock = 14, up = 16, fx = item.fx, bag = bag })
				end)
			end },
			{ 2.8, function()
				S.fade(A, 0.4)
				S.fade(B, 0.4)
				S.fade(tab, 0.4)
				S.fade(label, 0.4)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				save(ps, item)
			end, "partita salvata")
		end,
	}
end
