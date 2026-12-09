-- PASSAPORTO (stella K, shield): documenti in regola, e i colpi tornano al mittente come sempre. In piu'
-- un passaporto gigante vola davanti al nemico come un severo controllore e per terra si dipinge la LINEA
-- GIALLA del controllo documenti. Il passaporto apre e chiude la copertina come una bocca: "DIETRO LA LINEA
-- GIALLA!", e la linea scivola avanti e lo spinge indietro (il cerchio e' l'avviso). Lui non basta mai:
-- "PIU' INDIETRO!", la linea lampeggia e lo spinge via ancora piu' forte. "ECCO, COSI'. IN ORDINE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(255, 215, 40)
	local PAGE = Color3.fromRGB(240, 235, 215)
	local W = 8

	local function control(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cB = item.colors[1] or Color3.fromRGB(120, 25, 40)
		local cG = item.colors[2] or Color3.fromRGB(225, 185, 70)
		local c = G.fxColor(item.fx, YELLOW)
		G.after(0.25, function()
			if not (u.alive and u.root) then
				return
			end
			local e = S.enemy(u, 45)
			local P = S.ground(e and G.pos(e) or S.front(u, 14, ps.aim))
			local d = G.flatDir(G.pos(u), P)
			if d.Magnitude < 0.1 then
				d = S.dir(u, ps.aim)
			end
			local sd = Vector3.new(-d.Z, 0, d.X)
			local L = 3.3
			local line = S.part({ size = Vector3.new(0.1, 0.12, 0.9), color = YELLOW, neon = true, life = L })
			local back = S.part({ size = Vector3.new(2.4, 3.2, 0.15), color = cB, life = L })
			local cover = S.part({ size = Vector3.new(2.4, 3.2, 0.15), color = cB, life = L })
			local page = S.part({ size = Vector3.new(2.2, 3, 0.1), color = PAGE, life = L })
			local emblem = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.2), color = cG, mat = "Metal", life = L })
			-- lp = centro della linea, lw = lunghezza dipinta, bp = dove vola il passaporto, open = bocca
			local st = { lp = P - d * 2.6, lw = 0, bp = G.pos(u) + UP * 3, open = 0, talk = false }
			S.loop(function(dt, t)
				if not line.Parent then
					return false
				end
				line.Size = Vector3.new(math.max(0.1, st.lw), 0.12, 0.9)
				line.CFrame = CFrame.lookAt(st.lp + UP * 0.08, st.lp + UP * 0.08 + d)
				local o = st.talk and (0.35 + 0.35 * math.sin(t * 22)) or st.open
				local base = CFrame.lookAt(st.bp, st.bp + d)
				back.CFrame = base
				page.CFrame = base * CFrame.new(0, 0, -0.1)
				local cc = base * CFrame.new(-1.2, 0, -0.2) * CFrame.Angles(0, o * 1.6, 0) * CFrame.new(1.2, 0, 0)
				cover.CFrame = cc
				emblem.CFrame = cc * CFrame.new(0, 0.3, -0.1)
				return u.alive
			end, L)
			local function say(txt, dur)
				st.talk = true
				S.say(back, txt, cG, dur)
				G.after(dur, function()
					st.talk = false
				end, "passaporto parla")
			end
			local function shove(Q, t0, dmg, opts, txt)
				G.after(t0, function()
					if not u.alive then
						return
					end
					local from = st.lp
					local to = Q + d * 3.5
					S.anim(0.22, function(a)
						st.lp = from:Lerp(to, S.ease.out(a))
					end)
					S.show("label", Q + UP * 6, { tx = txt, c = c, size = 1.2 })
					S.hit(u, Q, 3.8, dmg, opts)
				end, "passaporto spinta")
			end
			S.anim(0.3, function(a)
				st.bp = (G.pos(u) + UP * 3):Lerp(P - d * 2.6 + sd * 4.5 + UP * 4, S.ease.out(a))
				st.lw = W * a
			end)
			S.warn(P, 3.8, 0.95, c)
			S.seq({
				{ 0.3, function()
					say("DIETRO LA LINEA GIALLA!", 0.7)
				end },
			})
			shove(P, 0.95, 5 * k, { knock = 20, fx = item.fx, bag = bag }, "PASSO INDIETRO!")
			S.seq({
				{ 1.35, function()
					local Q = (e and e.alive ~= false) and S.ground(G.pos(e)) or (P + d * 3)
					st.Q = Q
					say("PIU' INDIETRO!", 0.6)
					S.anim(0.2, function(a)
						st.lp = st.lp:Lerp(Q - d * 2.6, a)
						st.bp = st.bp:Lerp(Q - d * 2.6 + sd * 4.5 + UP * 4, a)
					end)
					S.warn(Q, 4.2, 0.7, c)
					S.anim(0.7, function(a)
						if line.Parent then
							line.Color = (math.floor(a * 10) % 2 == 0) and c or Color3.fromRGB(230, 60, 40)
						end
					end)
				end },
				{ 2.05, function()
					if not (u.alive and st.Q) then
						return
					end
					local Q = st.Q
					local from = st.lp
					S.anim(0.2, function(a)
						st.lp = from:Lerp(Q + d * 5, S.ease.out(a))
					end)
					S.show("label", Q + UP * 6, { tx = "MOLTO PIU' INDIETRO!", c = c, size = 1.3 })
					S.shake(Q, 0.4)
					S.hit(u, Q, 4.2, 8 * k, { knock = 34, up = 8, fx = item.fx, bag = bag })
				end },
				{ 2.5, function()
					say("ECCO, COSI'. IN ORDINE!", 0.5)
				end },
				{ 2.95, function()
					S.fade(line, 0.3)
					S.fade(back, 0.3)
					S.fade(cover, 0.3)
					S.fade(page, 0.3)
					S.fade(emblem, 0.3)
				end },
			})
		end, "passaporto")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			control(ps, item)
		end,
	}
end
