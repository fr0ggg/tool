-- TAPPETONE (stella K, shield): il materassone che fa affondare e rimbalzare i colpi resta. In piu' un
-- secondo tappetone blu si mette a fare le CAPRIOLE da solo verso il nemico: si ribalta sul bordo e
-- avanza, "FLOP!", "FLOP!" (ogni volta il cerchio segna dove cadra'), e al terzo ribaltone gli atterra
-- addosso tutto morbido: "SPLOFF!", lo schiaccia per un attimo e sbuffa via l'aria: "PFFF!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(50, 100, 220)
	local GREY = Color3.fromRGB(170, 175, 185)

	local function capriole(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cM = item.colors[1] or BLUE
		local cS = item.colors[2] or GREY
		local c = G.fxColor(item.fx, cM)
		local P = S.ground(G.pos(e))
		local O = S.ground(G.pos(u))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local A = O + d * 2.5
		local D = math.max(9, (Vector3.new(P.X, A.Y, P.Z) - A).Magnitude)
		local Lm = math.clamp(D / 3.5, 2.6, 6)
		local TH = 1.2
		local mat = S.part({ size = Vector3.new(4.4, TH, Lm), color = cM, mat = "Fabric", life = 3.3 })
		local band = S.part({ size = Vector3.new(4.5, TH * 0.5, Lm * 0.3), color = cS, mat = "Fabric", life = 3.3 })
		local st = { cf = S.face(A + d * (Lm / 2) + UP * (TH / 2), d) }
		S.loop(function(dt, t)
			if not mat.Parent then
				return false
			end
			mat.CFrame = st.cf
			band.CFrame = st.cf
			return true
		end, 3.3)
		S.say(u.model, "CAPRIOLE!", c, 0.7)
		-- una capriola: si ribalta sul bordo davanti e avanza di una lunghezza
		local function flop(i, word, dmg, opts, r)
			local H = A + d * (i * Lm)
			local hcf = S.face(H + UP * (TH / 2), d)
			S.anim(0.35, function(a)
				local th = math.pi * S.ease.inOut(a)
				st.cf = hcf * CFrame.Angles(-th, 0, 0) * CFrame.new(0, 0, Lm / 2)
			end, function()
				if not u.alive then
					return
				end
				local C = S.ground(H + d * (Lm / 2))
				S.show("label", C + UP * 4.5, { tx = word, c = c, size = 0.8 + 0.2 * i })
				S.fx("thud", { pos = C, r = r })
				S.hit(u, C, r, dmg * k, opts)
			end)
		end
		local seq = {}
		for i = 1, 3 do
			local C = S.ground(A + d * (i * Lm + Lm / 2))
			local r = Lm / 2 + 0.8
			local last = i == 3
			seq[#seq + 1] = { (i - 1) * 0.6, function()
				S.warn(C, r, last and 0.85 or 0.7, c)
			end }
			seq[#seq + 1] = { (i - 1) * 0.6 + (last and 0.5 or 0.35), function()
				if last then
					flop(i, "SPLOFF!", 8, { knock = 18, up = 8, stun = 0.6, fx = item.fx, bag = bag }, r)
				else
					flop(i, "FLOP!", 3, { knock = 6, up = 4, fx = item.fx, bag = bag }, r)
				end
			end }
		end
		seq[#seq + 1] = { 2.2, function()
			local C = S.ground(A + d * (3.5 * Lm))
			S.say(C + UP * 3, "PFFF!", cS, 0.6)
			S.show("smoke", C + UP, { c = cS, n = 10 })
		end }
		seq[#seq + 1] = { 2.8, function()
			S.fade(mat, 0.4)
			S.fade(band, 0.4)
		end }
		S.seq(seq)
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				capriole(ps, item)
			end, "tappetone")
		end,
	}
end
