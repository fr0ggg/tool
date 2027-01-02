-- DISPOSITIVO DI OCCULTAMENTO (stella L, buff): diventi invisibile e piu' veloce come sempre. In piu' il
-- bottone ha nascosto anche qualcos'altro: accanto al nemico l'aria tremola ("C'E' QUALCOSA..."), una riga
-- di luce sale dal suolo e rivela, pezzo per pezzo, un BRACCIO ROBOTICO che era li' da sempre: "ERA QUI DA
-- SEMPRE!". Si piega di scatto e gli molla uno schiaffone (il cerchio e' l'avviso), poi sparisce di nuovo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DARK = Color3.fromRGB(40, 44, 55)
	local CYAN = Color3.fromRGB(70, 230, 255)

	local function reveal(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		local d0 = S.dir(u, ps.aim)
		local P = S.ground(e and G.pos(e) or (G.pos(u) + d0 * 14))
		local k = S.mul(item)
		local bag = { item = item }
		local cD = item.colors[1] or DARK
		local cN = item.colors[2] or CYAN
		local c = G.fxColor(item.fx, cN)
		local f = G.flatDir(G.pos(u), P)
		if f.Magnitude < 0.1 then
			f = d0
		end
		local side = Vector3.new(-f.Z, 0, f.X)
		local A = S.ground(P - side * 4.5)
		local toP = G.flatDir(A, P)
		local L = 2.6
		-- pezzi del braccio: { parte, altezza dove la scansione la rivela, cf locale dalla spalla }
		local pieces = {
			{ S.part({ shape = "Cylinder", size = Vector3.new(1, 3, 3), color = cD, mat = "Metal", transp = 1, life = L }), 0.3, nil },
			{ S.part({ size = Vector3.new(1.1, 4, 1.1), color = cD, mat = "Metal", transp = 1, life = L }), 2.5, CFrame.new(0, 2, 0) },
			{ S.part({ shape = "Ball", size = Vector3.new(1.5, 1.5, 1.5), color = cN, neon = true, transp = 1, life = L }), 4.5, CFrame.new(0, 4, 0) },
			{ S.part({ size = Vector3.new(0.9, 3.4, 0.9), color = cD, mat = "Metal", transp = 1, life = L }), 6, CFrame.new(0, 5.7, 0) },
			{ S.part({ size = Vector3.new(2.4, 0.6, 1.6), color = cN, neon = true, transp = 1, life = L }), 7.5, CFrame.new(0, 7.5, 0) },
		}
		local shimmer = S.part({ size = Vector3.new(2.5, 8, 2.5), color = cN, mat = "Glass", transp = 0.85, life = 1.1 })
		local scan = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 4, 4), color = cN, neon = true, transp = 0.2, life = 1.1 })
		local st = { scan = -1, th = 0 }
		S.loop(function(dt, t)
			if not pieces[1][1].Parent then
				return false
			end
			local base = S.face(A, toP)
			local shoulder = base * CFrame.new(0, 1, 0) * CFrame.Angles(-st.th, 0, 0)
			for i = 1, #pieces do
				local pc = pieces[i]
				pc[1].CFrame = pc[3] and (shoulder * pc[3]) or (base * CFrame.new(0, 0.5, 0) * CFrame.Angles(0, 0, math.pi / 2))
				if st.scan >= 0 then
					pc[1].Transparency = (st.scan >= pc[2]) and 0 or 1
				end
			end
			if shimmer.Parent then
				shimmer.CFrame = CFrame.new(A + UP * 4 + Vector3.new(math.sin(t * 13) * 0.2, 0, math.cos(t * 11) * 0.2))
			end
			if scan.Parent then
				scan.CFrame = CFrame.new(A + UP * math.max(0, st.scan)) * CFrame.Angles(0, 0, math.pi / 2)
			end
			return u.alive or t < L
		end, L)
		S.say(u.model, "BIP... BIP...", cN, 0.7)
		S.say(A + UP * 9, "C'E' QUALCOSA...", cN, 0.8)
		S.warn(P, 4, 1.3, c)
		S.seq({
			{ 0.4, function()
				st.scan = 0
				S.anim(0.6, function(a)
					st.scan = a * 9
				end, function()
					S.fade(scan, 0.15)
					S.fade(shimmer, 0.15)
				end)
			end },
			{ 1.0, function()
				S.show("label", A + UP * 10, { tx = "ERA QUI DA SEMPRE!", c = cN, size = 1.1 })
				S.anim(0.3, function(a)
					st.th = -0.3 * a
				end)
			end },
			{ 1.3, function()
				S.anim(0.15, function(a)
					st.th = -0.3 + 1.9 * a
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "SCIAFF!", c = Color3.new(1, 1, 1), size = 1.4 })
					S.shake(P, 0.5)
					S.hit(u, P, 4, 10 * k, { knock = 32, up = 10, fx = item.fx, bag = bag })
				end)
			end },
			{ 1.9, function()
				S.show("glitch", A, { c = cN, h = 8, dur = 0.6 })
				for i = 1, #pieces do
					S.fade(pieces[i][1], 0.4)
				end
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
				reveal(ps, item)
			end, "occultamento")
		end,
	}
end
