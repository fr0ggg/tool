-- PROSCIUTTO (stella J, melee): le clavate di prosciutto restano. Al primo colpo e poi ogni quarto,
-- sopra il nemico compare la trave della salumeria con TRE PROSCIUTTI appesi alle corde, tirati
-- indietro come pendoli ("SALUMERIA APERTA!"). Per terra si accende la corsia dove passeranno. Li lasci
-- andare: "DONG!" passano tutti insieme sul nemico... e tornano indietro dall'altra parte: "E RIDONG!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local HAM = Color3.fromRGB(220, 120, 120)
	local FAT = Color3.fromRGB(250, 240, 230)
	local WOOD = Color3.fromRGB(130, 85, 50)
	local ROPE = Color3.fromRGB(215, 195, 150)
	local LEN = 9
	local AMP = 1.15

	local function salumeria(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local cH = item.colors[1] or HAM
		local cF = item.colors[2] or FAT
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 200, 120))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local right = Vector3.new(-d.Z, 0, d.X)
		local top = P + UP * (LEN + 3)
		local L = 3.3
		S.part({ size = Vector3.new(10, 0.8, 0.8), cf = S.face(top, d) * CFrame.new(0, 0.4, 0), color = WOOD, mat = "Wood", life = L })
		local hams = {}
		for i = 1, 3 do
			hams[i] = {
				q = top + right * ((i - 2) * 3.2),
				meat = S.part({ shape = "Ball", size = Vector3.new(2.8, 2.8, 2.8), color = cH, life = L }),
				bone = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 0.6, 0.6), color = cF, life = L }),
				rope = S.part({ size = Vector3.new(0.15, LEN, 0.15), color = ROPE, mat = "Fabric", life = L }),
			}
		end
		local st = { th = -AMP }
		local function where(h, th)
			return h.q + (UP * -math.cos(th) + d * math.sin(th)) * LEN
		end
		local function put()
			for i = 1, 3 do
				local h = hams[i]
				if h.meat.Parent then
					local th = st.th + (i - 2) * 0.04
					local p = where(h, th)
					local axis = CFrame.lookAt(h.q, p) -- -Z verso il prosciutto
					h.rope.CFrame = CFrame.lookAt((h.q + p) / 2, p) * CFrame.Angles(math.pi / 2, 0, 0)
					h.meat.CFrame = CFrame.new(p)
					h.bone.CFrame = axis * CFrame.new(0, 0, -(LEN - 1.8)) * CFrame.Angles(0, math.pi / 2, 0)
				end
			end
		end
		put()
		S.say(hams[2].meat, "SALUMERIA APERTA!", cH, 0.8)
		local lane = LEN * math.sin(AMP) * 2
		S.part({ size = Vector3.new(10, 0.06, lane), cf = S.face(P + UP * 0.08, d), color = c, neon = true, transp = 0.65, life = 2.1 })
		S.warn(P, 3.5, 0.95, c)
		-- un'oscillazione: da "from" a "to"; colpisce chi i prosciutti attraversano
		local function swing(from, to, dmg, word)
			local seen = {}
			local last = {}
			for i = 1, 3 do
				last[i] = where(hams[i], st.th)
			end
			local said = false
			S.anim(0.7, function(a)
				st.th = from + (to - from) * (1 - math.cos(a * math.pi)) / 2
				put()
				if not u.alive then
					return
				end
				for i = 1, 3 do
					local p = where(hams[i], st.th)
					S.sweep(u, last[i], p, 1.6, dmg * k, { knock = 20, up = 6, fx = item.fx, bag = w }, seen)
					last[i] = p
				end
				if not said and a >= 0.5 then
					said = true
					S.show("label", P + UP * 6, { tx = word, c = cH, size = 1.2 })
					S.shake(P, 0.4)
				end
			end)
		end
		S.seq({
			{ 0.6, function()
				swing(-AMP, AMP, 7, "DONG!")
			end },
			{ 1.0, function()
				S.warn(P, 3.5, 0.85, c)
				S.say(P + UP * 5, "E RITORNO...", cH, 0.6)
			end },
			{ 1.3, function()
				swing(AMP, -AMP * 0.6, 6, "E RIDONG!")
			end },
			{ 2.0, function()
				S.anim(0.6, function(a)
					st.th = -AMP * 0.6 * (1 - a)
					put()
				end)
			end },
			{ 2.7, function()
				for i = 1, 3 do
					S.fade(hams[i].meat, 0.4)
					S.fade(hams[i].bone, 0.4)
					S.fade(hams[i].rope, 0.4)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			salumeria(ps, item, w)
		end,
	}
end
