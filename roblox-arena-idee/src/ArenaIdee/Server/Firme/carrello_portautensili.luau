-- CARRELLO PORTAUTENSILI (stella S, mount): ci salti sopra e sfrecci per l'officina sparando bulloni come
-- sempre. Ogni tanto pero' inchioda davanti al nemico e apre i cassetti uno dopo l'altro, "CLAC CLAC CLAC
-- CLAC!", ognuno piu' fuori di quello sopra: una scaletta. Dal cassetto in alto esce una SFERA D'ACCIAIO
-- gigante che scende i gradini, "TIN! TON! TAN!", e rotola per terra dritta sul nemico lungo la corsia
-- accesa: "STRIKE!". Poi i cassetti si richiudono a cascata.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(200, 40, 35)
	local STEEL = Color3.fromRGB(200, 205, 215)
	local NUM = 4

	local function drawers(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cR = item.colors[1] or RED
		local cS = item.colors[2] or STEEL
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 200, 60))
		S.hold(me, 2.8)
		local M = S.ground(G.pos(me))
		local P = S.ground(G.pos(t))
		local d = G.flatDir(M, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local H = math.clamp(S.height(model), 2.5, 5)
		local L = 2.8
		local box, knob = {}, {}
		local step = H / NUM
		for i = 1, NUM do
			box[i] = S.part({ size = Vector3.new(2.6, step * 0.85, 2), color = cR, mat = "Metal", life = L })
			knob[i] = S.part({ size = Vector3.new(1.4, 0.2, 0.25), color = cS, mat = "Metal", life = L })
		end
		local ball = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = cS, mat = "Metal", transp = 1, life = L })
		-- out[i] = quanto e' fuori il cassetto i (1 = quello in alto)
		local st = { out = { 0, 0, 0, 0 } }
		local function drawerCf(i)
			local y = H - (i - 0.5) * step
			local p = M + d * (1 + st.out[i]) + UP * y
			return CFrame.lookAt(p, p + d)
		end
		S.loop(function()
			if not box[1].Parent then
				return false
			end
			for i = 1, NUM do
				local cf = drawerCf(i)
				box[i].CFrame = cf
				knob[i].CFrame = cf * CFrame.new(0, 0, -1.1)
			end
			return S.alive(rec) and me.alive
		end, L)
		S.say(model, "CASSETTO DEI CUSCINETTI!", cS, 0.8)
		for i = 1, NUM do
			G.after(0.08 * i, function()
				S.anim(0.15, function(a)
					st.out[i] = (i * 0.8) * S.ease.out(a)
				end)
				S.show("label", M + UP * (H - (i - 0.5) * step) + d * 2, { tx = "CLAC", c = cR, size = 0.5 })
			end, "carrello cassetto")
		end
		local START = 0.5
		G.after(START - 0.2, function()
			S.warn(P, 3.2, 1.1, c)
			S.warn(M:Lerp(P, 0.5), 2.4, 0.9, c)
		end, "carrello avviso")
		G.after(START, function()
			if not (S.alive(rec) and me.alive) then
				return
			end
			ball.Transparency = 0
			-- punti: sopra ogni gradino (bordo esterno del cassetto)
			local pts = {}
			for i = 1, NUM do
				local cf = drawerCf(i)
				pts[i] = cf.Position + UP * (step * 0.42 + 0.8) - d * 0.3
			end
			local floor = M + d * (2 + NUM * 0.8 + 0.6) + UP * 0.8
			local WORDS = { "TIN!", "TON!", "TAN!", "TUN!" }
			local hop = 0.15
			for i = 1, NUM do
				G.after(hop * (i - 1), function()
					local a0 = (i == 1) and pts[1] or pts[i - 1]
					S.fly(ball, a0, pts[i], hop, 0.8)
					S.show("label", pts[i] + UP * 1.5, { tx = WORDS[i], c = cS, size = 0.55 })
				end, "carrello gradino")
			end
			G.after(hop * NUM, function()
				S.fly(ball, pts[NUM], floor, hop, 0.6, function()
					-- rotola verso il nemico da dove e' atterrata (anche se il nemico e' attaccato al carrello)
					local rd = G.flatDir(floor, P)
					if rd.Magnitude < 0.1 or (P - floor).Magnitude < 1 then
						rd = d
					end
					local endP = S.ground(P) + rd * 6 + UP * 0.8
					local from = floor
					local last = floor
					local seen = {}
					local dist = (endP - from).Magnitude
					S.anim(dist / 34, function(a)
						local p = from:Lerp(endP, a)
						ball.CFrame = CFrame.new(p) * CFrame.Angles(0, 0, -a * dist / 0.8)
						if S.alive(rec) and me.alive then
							local hits = S.sweep(me, last + UP * 1.2, p + UP * 1.2, 2.2, 10 * k, { knock = 32, up = 10, fx = item.fx, bag = rec }, seen)
							if #hits > 0 then
								S.show("label", p + UP * 4, { tx = "STRIKE!", c = c, size = 1.3 })
								S.shake(p, 0.3)
							end
						end
						last = p
					end, function()
						S.fade(ball, 0.25)
					end)
				end)
			end, "carrello rotola")
		end, "carrello sfera")
		G.after(1.9, function()
			for i = NUM, 1, -1 do
				G.after(0.07 * (NUM - i), function()
					local o = st.out[i]
					S.anim(0.12, function(a)
						st.out[i] = o * (1 - a)
					end)
				end, "carrello chiude")
			end
			S.show("label", M + UP * (H + 2), { tx = "CLAC CLAC CLAC!", c = cR, size = 0.8 })
		end, "carrello chiusura")
		G.after(2.45, function()
			for i = 1, NUM do
				S.fade(box[i], 0.2)
				S.fade(knob[i], 0.2)
			end
		end, "carrello via")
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
				pause = 2.8,
				next = G.now() + 0.4,
				fn = function(me, t)
					return drawers(me, t, rec)
				end,
			}
		end,
	}
end
